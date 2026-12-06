using EduAnalyzer.Api.Models;
using EduAnalyzer.Api.Services;
using Microsoft.AspNetCore.Mvc;

namespace EduAnalyzer.Api.Controllers;

[ApiController]
[Route("api/assessments")]
public class AssessmentsController : ControllerBase
{
    private readonly IQuestionGeneratorService _generator;
    private readonly ILearningAnalyzerService _analyzer;
    private readonly ILogger<AssessmentsController> _logger;

    public AssessmentsController(
        IQuestionGeneratorService generator,
        ILearningAnalyzerService analyzer,
        ILogger<AssessmentsController> logger)
    {
        _generator = generator;
        _analyzer = analyzer;
        _logger = logger;
    }

    [HttpPost("generate")]
    public async Task<ActionResult<Assessment>> Generate([FromBody] GenerateAssessmentRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.FileName))
            return BadRequest(new { message = "File name is required." });
        if (string.IsNullOrWhiteSpace(request.Content))
            return BadRequest(new { message = "No readable text was extracted from the uploaded file." });
        if (request.Content.Length < 80)
            return BadRequest(new { message = "The extracted file content is too short to generate a reliable assessment." });

        try
        {
            return Ok(await _generator.GenerateAsync(request.Content, request.FileName, request.Language));
        }
        catch (HttpRequestException ex)
        {
            _logger.LogError(ex, "Gemini question generation request failed for {FileName}", request.FileName);
            return StatusCode(502, new { message = ex.Message });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to generate assessment for {FileName}", request.FileName);
            return StatusCode(500, new { message = "Question generation failed. Check the server logs and Gemini configuration." });
        }
    }

    [HttpPost("analyze")]
    public async Task<ActionResult<AnalysisResult>> Analyze([FromBody] AnalyzeAssessmentRequest request)
    {
        if (request.Assessment is null || string.IsNullOrWhiteSpace(request.Assessment.Id))
            return BadRequest(new { message = "A valid assessment is required." });
        if (request.Assessment.Questions is null || request.Assessment.Questions.Count == 0)
            return BadRequest(new { message = "The assessment does not contain any questions." });

        if (request.Assessment.Questions.Any(q => string.IsNullOrWhiteSpace(q.Id)))
            return BadRequest(new { message = "Every assessment question must have an ID." });
        if (request.Assessment.Questions.Select(q => q.Id).Distinct(StringComparer.Ordinal).Count() != request.Assessment.Questions.Count)
            return BadRequest(new { message = "The assessment contains duplicate question IDs." });

        var answers = request.Answers ?? new List<StudentAnswer>();
        if (answers.Any(a => a is null || string.IsNullOrWhiteSpace(a.QuestionId)))
            return BadRequest(new { message = "Every submitted answer must reference a question ID." });
        var questionMap = request.Assessment.Questions.ToDictionary(q => q.Id, StringComparer.Ordinal);
        if (answers.Any(a => !questionMap.ContainsKey(a.QuestionId)))
            return BadRequest(new { message = "One or more submitted answers do not belong to this assessment." });
        if (answers.GroupBy(a => a.QuestionId).Any(g => g.Count() > 1))
            return BadRequest(new { message = "Duplicate answers were submitted for the same question." });
        foreach (var answer in answers)
        {
            if (answer.SelectedOptionId is null) continue;
            var question = questionMap[answer.QuestionId];
            if (question.Options is null || !question.Options.Any(option => option.Id == answer.SelectedOptionId))
                return BadRequest(new { message = $"Invalid selected option for question {question.Number}." });
        }

        try
        {
            return Ok(await _analyzer.AnalyzeAsync(request.Assessment, answers));
        }
        catch (HttpRequestException ex)
        {
            _logger.LogError(ex, "Gemini learning analysis request failed for assessment {AssessmentId}", request.Assessment.Id);
            return StatusCode(502, new { message = ex.Message });
        }
        catch (InvalidOperationException ex)
        {
            _logger.LogError(ex, "Gemini returned an unusable analysis for assessment {AssessmentId}", request.Assessment.Id);
            return StatusCode(502, new { message = ex.Message });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to analyze assessment {AssessmentId}", request.Assessment.Id);
            return StatusCode(500, new { message = "Learning analysis failed. Check the server logs and Gemini configuration." });
        }
    }
}
