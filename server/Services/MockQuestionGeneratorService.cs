using EduAnalyzer.Api.Data;
using EduAnalyzer.Api.Models;

namespace EduAnalyzer.Api.Services;

/// <summary>
/// Deterministic, simulated implementation of the Question Generator.
/// Returns realistic sample content so the full product journey works
/// without any AI provider configured. Replace with a real HTTP call to
/// an LLM provider when ready — the interface stays the same.
/// </summary>
public class MockQuestionGeneratorService : IQuestionGeneratorService
{
    private static readonly TimeSpan SimulatedLatency = TimeSpan.FromMilliseconds(900);

    public async Task<Assessment> GenerateAsync(string content, string fileName, string language)
    {
        await Task.Delay(SimulatedLatency);

        // A real implementation would send `content` to an LLM with a prompt
        // that asks it to extract topics and write MCQ + explanation
        // questions in the requested `language`, then parse the structured
        // JSON response into an Assessment.
        var lang = language == "ar" ? "ar" : "en";
        return SampleAssessmentData.Build(lang, fileName);
    }
}
