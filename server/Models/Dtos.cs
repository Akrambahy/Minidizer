namespace EduAnalyzer.Api.Models;

/// <summary>Request body for POST /api/assessments/generate</summary>
public class GenerateAssessmentRequest
{
    public string Content { get; set; } = "";
    public string FileName { get; set; } = "";

    /// <summary>"en" | "ar" — language to generate the assessment's content in.</summary>
    public string Language { get; set; } = "en";
}

/// <summary>Request body for POST /api/assessments/analyze</summary>
public class AnalyzeAssessmentRequest
{
    public Assessment Assessment { get; set; } = new();
    public List<StudentAnswer> Answers { get; set; } = new();
}
