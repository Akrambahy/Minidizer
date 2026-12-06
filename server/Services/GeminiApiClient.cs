using System.Net;
using System.Text;
using System.Text.Json;

namespace EduAnalyzer.Api.Services;

/// <summary>HTTP client for Gemini generateContent. API credentials stay on the server.</summary>
public sealed class GeminiApiClient
{
    private readonly HttpClient _http;
    private readonly IConfiguration _configuration;
    private readonly ILogger<GeminiApiClient> _logger;

    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web)
    {
        PropertyNameCaseInsensitive = true
    };

    public GeminiApiClient(HttpClient http, IConfiguration configuration, ILogger<GeminiApiClient> logger)
    {
        _http = http;
        _configuration = configuration;
        _logger = logger;
        _http.Timeout = TimeSpan.FromSeconds(120);
    }

    public async Task<T> GenerateJsonAsync<T>(string prompt, object? responseJsonSchema = null, CancellationToken cancellationToken = default)
    {
        var apiKey = _configuration["Gemini:ApiKey"];
        if (string.IsNullOrWhiteSpace(apiKey))
            throw new InvalidOperationException("Gemini API key is missing. Set Gemini__ApiKey as an environment variable or use .NET User Secrets.");

        var model = _configuration["Gemini:Model"];
        if (string.IsNullOrWhiteSpace(model)) model = "gemini-3.5-flash-lite";

        var generationConfig = new Dictionary<string, object>
        {
            ["responseMimeType"] = "application/json",
            ["temperature"] = 0.2,
            ["topP"] = 0.85,
            ["maxOutputTokens"] = 8192
        };
        if (responseJsonSchema is not null)
            generationConfig["responseJsonSchema"] = responseJsonSchema;

        var payload = new
        {
            contents = new[] { new { role = "user", parts = new[] { new { text = prompt } } } },
            generationConfig
        };

        using var request = new HttpRequestMessage(
            HttpMethod.Post,
            $"https://generativelanguage.googleapis.com/v1beta/models/{Uri.EscapeDataString(model)}:generateContent");
        request.Headers.Add("x-goog-api-key", apiKey);
        request.Content = new StringContent(JsonSerializer.Serialize(payload), Encoding.UTF8, "application/json");

        using var response = await _http.SendAsync(request, HttpCompletionOption.ResponseHeadersRead, cancellationToken);
        var responseBody = await response.Content.ReadAsStringAsync(cancellationToken);
        if (!response.IsSuccessStatusCode)
        {
            var providerMessage = TryReadProviderError(responseBody);
            _logger.LogError("Gemini API request failed. HTTP {StatusCode}; provider message: {ProviderMessage}",
                (int)response.StatusCode, providerMessage);
            var friendlyMessage = response.StatusCode switch
            {
                HttpStatusCode.Unauthorized or HttpStatusCode.Forbidden => "Gemini rejected the API key. Create a new key and verify Gemini API access.",
                (HttpStatusCode)429 => "Gemini quota or rate limit reached. Wait and try again, or check your AI Studio quota.",
                HttpStatusCode.ServiceUnavailable or HttpStatusCode.BadGateway => "Gemini is temporarily unavailable. Please try again shortly.",
                _ => $"Gemini API request failed ({(int)response.StatusCode}). {providerMessage}"
            };
            throw new HttpRequestException(friendlyMessage, null, response.StatusCode);
        }

        using var document = JsonDocument.Parse(responseBody);
        if (!document.RootElement.TryGetProperty("candidates", out var candidates) || candidates.GetArrayLength() == 0)
        {
            var blockReason = document.RootElement.TryGetProperty("promptFeedback", out var feedback)
                && feedback.TryGetProperty("blockReason", out var reason) ? reason.GetString() : null;
            throw new InvalidOperationException(string.IsNullOrWhiteSpace(blockReason)
                ? "Gemini returned no candidate. Try a shorter or clearer request."
                : $"Gemini blocked the request: {blockReason}.");
        }

        var candidate = candidates[0];
        var finishReason = candidate.TryGetProperty("finishReason", out var finish) ? finish.GetString() : null;
        if (string.Equals(finishReason, "MAX_TOKENS", StringComparison.OrdinalIgnoreCase))
            throw new InvalidOperationException("Gemini response was truncated. Reduce the number of questions or increase the output token limit.");

        if (!candidate.TryGetProperty("content", out var content)
            || !content.TryGetProperty("parts", out var parts))
            throw new InvalidOperationException("Gemini returned an empty response body.");

        var candidateText = string.Join("\n", parts.EnumerateArray()
            .Where(part => part.TryGetProperty("text", out _))
            .Select(part => part.GetProperty("text").GetString())
            .Where(text => !string.IsNullOrWhiteSpace(text)));

        if (string.IsNullOrWhiteSpace(candidateText))
            throw new InvalidOperationException("Gemini returned no text. Please try again.");

        try
        {
            var json = ExtractJson(candidateText);
            var result = JsonSerializer.Deserialize<T>(json, JsonOptions);
            return result ?? throw new InvalidOperationException("Gemini returned JSON that could not be deserialized.");
        }
        catch (JsonException ex)
        {
            _logger.LogError(ex, "Gemini returned invalid JSON for {Model}", model);
            throw new InvalidOperationException("Gemini returned an invalid analysis format. Please retry the analysis.", ex);
        }
    }

    private static string TryReadProviderError(string responseBody)
    {
        try
        {
            using var doc = JsonDocument.Parse(responseBody);
            return doc.RootElement.GetProperty("error").GetProperty("message").GetString() ?? "No provider details.";
        }
        catch { return "No provider details."; }
    }

    private static string ExtractJson(string text)
    {
        var cleaned = text.Trim();
        if (cleaned.StartsWith("```", StringComparison.Ordinal))
        {
            var firstNewLine = cleaned.IndexOf('\n');
            if (firstNewLine >= 0) cleaned = cleaned[(firstNewLine + 1)..];
            var closingFence = cleaned.LastIndexOf("```", StringComparison.Ordinal);
            if (closingFence >= 0) cleaned = cleaned[..closingFence];
        }

        var firstBrace = cleaned.IndexOf('{');
        var lastBrace = cleaned.LastIndexOf('}');
        if (firstBrace < 0 || lastBrace <= firstBrace)
            throw new JsonException("Gemini response did not contain a JSON object.");
        return cleaned[firstBrace..(lastBrace + 1)];
    }
}
