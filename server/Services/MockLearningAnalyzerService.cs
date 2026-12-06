using EduAnalyzer.Api.Models;

namespace EduAnalyzer.Api.Services;

/// <summary>
/// Deterministic, simulated implementation of the Learning Analyzer.
/// Scores MCQ correctness and explanation presence/length to derive the six
/// radar dimensions, per-topic knowledge gaps, and prioritized
/// recommendations. Replace with a real LLM call when ready — it should
/// receive the content, questions, correct answers, and the student's
/// answers/explanations, and return the same <see cref="AnalysisResult"/> shape.
/// </summary>
public class MockLearningAnalyzerService : ILearningAnalyzerService
{
    private static readonly TimeSpan SimulatedLatency = TimeSpan.FromMilliseconds(1100);

    public async Task<AnalysisResult> AnalyzeAsync(Assessment assessment, List<StudentAnswer> answers)
    {
        await Task.Delay(SimulatedLatency);

        var langAr = assessment.Language == "ar";
        var answerMap = answers.ToDictionary(a => a.QuestionId, a => a);

        var topicStats = new Dictionary<string, (int correct, int total, bool allExplained)>();
        var questionFeedback = new Dictionary<string, QuestionFeedback>();
        var correctCount = 0;
        var explainedCount = 0;

        foreach (var q in assessment.Questions)
        {
            answerMap.TryGetValue(q.Id, out var ans);
            var isCorrect = ans?.SelectedOptionId == q.CorrectOptionId;
            var hasExplanation = !string.IsNullOrWhiteSpace(ans?.Explanation) && ans!.Explanation.Trim().Length > 15;

            if (isCorrect) correctCount++;
            if (hasExplanation) explainedCount++;

            var stats = topicStats.TryGetValue(q.Topic, out var existing)
                ? existing
                : (correct: 0, total: 0, allExplained: true);
            stats = (stats.correct + (isCorrect ? 1 : 0), stats.total + 1, stats.allExplained && hasExplanation);
            topicStats[q.Topic] = stats;

            questionFeedback[q.Id] = new QuestionFeedback
            {
                QuestionId = q.Id,
                ExplanationQuality = !hasExplanation ? "weak" : isCorrect ? "strong" : "adequate",
                UnderstoodCorrectly = AnalysisLocalizer.UnderstoodCorrectly(isCorrect, hasExplanation, q.Topic, langAr),
                Misunderstood = AnalysisLocalizer.Misunderstood(isCorrect, q.ExpectedExplanation, langAr),
                SuggestedCorrection = AnalysisLocalizer.SuggestedCorrection(isCorrect, q.ExpectedExplanation, langAr),
                ExplanationEvaluation = AnalysisLocalizer.ExplanationEvaluation(ans?.Explanation is not null, hasExplanation, langAr),
            };
        }

        var total = assessment.Questions.Count == 0 ? 1 : assessment.Questions.Count;
        var mcqAccuracy = Round(correctCount / (double)total * 100);
        var explanationQuality = Round(explainedCount / (double)total * 70 + mcqAccuracy / 100.0 * 30);
        var conceptualUnderstanding = Round(mcqAccuracy * 0.6 + explanationQuality * 0.4);
        var criticalThinking = Round(explanationQuality * 0.55 + mcqAccuracy * 0.45);
        var knowledgeRetention = Round(mcqAccuracy * 0.7 + conceptualUnderstanding * 0.3);
        var overallScore = Round(
            mcqAccuracy * 0.35 + conceptualUnderstanding * 0.25 + criticalThinking * 0.2 + explanationQuality * 0.2);

        var radar = new List<RadarDimension>
        {
            new() { Dimension = langAr ? "الفهم المفاهيمي" : "Conceptual Understanding", Score = conceptualUnderstanding },
            new() { Dimension = langAr ? "الاحتفاظ بالمعرفة" : "Knowledge Retention", Score = knowledgeRetention },
            new() { Dimension = langAr ? "التفكير النقدي" : "Critical Thinking", Score = criticalThinking },
            new() { Dimension = langAr ? "مهارات التطبيق" : "Application Skills", Score = Round((mcqAccuracy + criticalThinking) / 2.0) },
            new() { Dimension = langAr ? "الاستدلال التحليلي" : "Analytical Reasoning", Score = Round((explanationQuality + conceptualUnderstanding) / 2.0) },
            new() { Dimension = langAr ? "حل المشكلات" : "Problem Solving", Score = Round((mcqAccuracy + explanationQuality) / 2.0) },
        };

        var knowledgeGaps = topicStats.Select(kvp =>
        {
            var (topic, (correct, topicTotal, allExplained)) = (kvp.Key, kvp.Value);
            var accuracy = correct / (double)topicTotal;
            var status = accuracy >= 0.75 ? "strong" : accuracy >= 0.4 ? "partial" : "weak";
            var severity = accuracy >= 0.75 ? "low" : accuracy >= 0.4 ? "medium" : "high";

            return new KnowledgeGap
            {
                Topic = topic,
                Status = status,
                Severity = severity,
                Problem = AnalysisLocalizer.GapProblem(status, topic, langAr),
                Evidence = AnalysisLocalizer.GapEvidence(topic, correct, topicTotal, allExplained, langAr),
                Suggestion = AnalysisLocalizer.GapSuggestion(status, topic, langAr),
            };
        }).ToList();

        var severityOrder = new Dictionary<string, int> { ["high"] = 0, ["medium"] = 1, ["low"] = 2 };
        var recommendations = knowledgeGaps
            .OrderBy(g => severityOrder[g.Severity])
            .Take(4)
            .Select((gap, i) => new Recommendation
            {
                Priority = i + 1,
                RelatedTopic = gap.Topic,
                Title = AnalysisLocalizer.RecommendationTitle(gap.Status, gap.Topic, langAr),
                Description = gap.Suggestion,
            })
            .ToList();

        return new AnalysisResult
        {
            AssessmentId = assessment.Id,
            OverallScore = overallScore,
            McqAccuracy = mcqAccuracy,
            ConceptualUnderstanding = conceptualUnderstanding,
            CriticalThinking = criticalThinking,
            ExplanationQuality = explanationQuality,
            KnowledgeRetention = knowledgeRetention,
            Radar = radar,
            KnowledgeGaps = knowledgeGaps,
            Recommendations = recommendations,
            QuestionFeedback = questionFeedback,
            AnalyzedAt = DateTime.UtcNow.ToString("o"),
        };
    }

    private static int Round(double n) => Math.Max(0, Math.Min(100, (int)Math.Round(n)));
}
