namespace EduAnalyzer.Api.Models;

public class RadarDimension
{
    public string Dimension { get; set; } = "";
    public int Score { get; set; }
}

public class KnowledgeGap
{
    public string Topic { get; set; } = "";

    /// <summary>"strong" | "partial" | "weak"</summary>
    public string Status { get; set; } = "partial";

    public string Problem { get; set; } = "";
    public string Evidence { get; set; } = "";

    /// <summary>"low" | "medium" | "high"</summary>
    public string Severity { get; set; } = "medium";

    public string Suggestion { get; set; } = "";
}

public class Recommendation
{
    public int Priority { get; set; }
    public string Title { get; set; } = "";
    public string Description { get; set; } = "";
    public string RelatedTopic { get; set; } = "";
}

public class QuestionFeedback
{
    public string QuestionId { get; set; } = "";
    public string UnderstoodCorrectly { get; set; } = "";
    public string Misunderstood { get; set; } = "";
    public string SuggestedCorrection { get; set; } = "";
    public string ExplanationEvaluation { get; set; } = "";

    /// <summary>"strong" | "adequate" | "weak"</summary>
    public string ExplanationQuality { get; set; } = "adequate";
}

/// <summary>The full output of the Learning Analyzer AI service for one submitted assessment.</summary>
public class AnalysisResult
{
    public string AssessmentId { get; set; } = "";
    public int OverallScore { get; set; }
    public int McqAccuracy { get; set; }
    public int ConceptualUnderstanding { get; set; }
    public int CriticalThinking { get; set; }
    public int ExplanationQuality { get; set; }
    public int KnowledgeRetention { get; set; }
    public List<RadarDimension> Radar { get; set; } = new();
    public List<KnowledgeGap> KnowledgeGaps { get; set; } = new();
    public List<Recommendation> Recommendations { get; set; } = new();
    public Dictionary<string, QuestionFeedback> QuestionFeedback { get; set; } = new();
    public string AnalyzedAt { get; set; } = DateTime.UtcNow.ToString("o");
}
