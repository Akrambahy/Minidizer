using EduAnalyzer.Api.Models;

namespace EduAnalyzer.Api.Services;

/// <summary>
/// AI Service 1 — turns raw educational content into a structured assessment.
/// Implementations can use Gemini or another provider without changing the controller contract.
/// </summary>
public interface IQuestionGeneratorService
{
    Task<Assessment> GenerateAsync(string content, string fileName, string language);
}
