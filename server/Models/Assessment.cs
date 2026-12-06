namespace EduAnalyzer.Api.Models;

/// <summary>One selectable answer for a multiple-choice question.</summary>
public class McqOption
{
    public string Id { get; set; } = "";
    public string Text { get; set; } = "";
}

/// <summary>A single generated assessment question: an MCQ plus a free-text explanation prompt.</summary>
public class Question
{
    public string Id { get; set; } = "";
    public int Number { get; set; }
    public string Topic { get; set; } = "";

    /// <summary>"easy" | "medium" | "hard"</summary>
    public string Difficulty { get; set; } = "medium";

    public string Prompt { get; set; } = "";
    public List<McqOption> Options { get; set; } = new();
    public string CorrectOptionId { get; set; } = "";
    public string ExpectedExplanation { get; set; } = "";
}

/// <summary>A generated assessment: the output of the Question Generator AI service.</summary>
public class Assessment
{
    public string Id { get; set; } = "";
    public string Title { get; set; } = "";
    public string SourceFileName { get; set; } = "";

    /// <summary>"en" | "ar" — the language the content was generated in.</summary>
    public string Language { get; set; } = "en";

    public List<string> Topics { get; set; } = new();
    public List<Question> Questions { get; set; } = new();
    public string CreatedAt { get; set; } = DateTime.UtcNow.ToString("o");
}
