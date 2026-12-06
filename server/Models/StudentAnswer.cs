namespace EduAnalyzer.Api.Models;

/// <summary>A student's response to one question: the chosen option plus their written reasoning.</summary>
public class StudentAnswer
{
    public string QuestionId { get; set; } = "";
    public string? SelectedOptionId { get; set; }
    public string Explanation { get; set; } = "";
}
