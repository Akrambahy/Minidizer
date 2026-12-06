using EduAnalyzer.Api.Models;

namespace EduAnalyzer.Api.Services;

/// <summary>
/// AI Service 2 — scores a student's attempt and produces the full learning
/// analysis (radar profile, knowledge gaps, recommendations, per-question
/// feedback). Implementations can use Gemini or another provider behind this interface.
/// </summary>
public interface ILearningAnalyzerService
{
    Task<AnalysisResult> AnalyzeAsync(Assessment assessment, List<StudentAnswer> answers);
}
