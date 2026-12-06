using EduAnalyzer.Api.Services;

var builder = WebApplication.CreateBuilder(args);

const string ClientCorsPolicy = "ClientCorsPolicy";
var clientOrigins = builder.Configuration
    .GetSection("ClientOrigins")
    .Get<string[]>() ?? new[] { "http://localhost:5173" };

builder.Services.AddCors(options =>
{
    options.AddPolicy(ClientCorsPolicy, policy =>
    {
        policy.WithOrigins(clientOrigins)
            .AllowAnyHeader()
            .AllowAnyMethod();
    });
});

builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// Real Gemini implementations use the same service interfaces and controller contracts.
builder.Services.AddHttpClient<GeminiApiClient>();
builder.Services.AddScoped<IQuestionGeneratorService, GeminiQuestionGeneratorService>();
builder.Services.AddScoped<ILearningAnalyzerService, GeminiLearningAnalyzerService>();

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseCors(ClientCorsPolicy);
app.UseAuthorization();
app.MapControllers();

app.MapGet("/api/health", () => Results.Ok(new { status = "ok" }));

app.Run();
