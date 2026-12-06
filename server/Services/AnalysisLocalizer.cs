namespace EduAnalyzer.Api.Services;

/// <summary>
/// Small text-template helper so the simulated analyzer can produce its
/// narrative output ("problem", "evidence", "suggestion", feedback, …) in
/// either English or Arabic. A real AI provider would generate this prose
/// itself, in whichever language the request asks for.
/// </summary>
public static class AnalysisLocalizer
{
    public static string GapProblem(string status, string topic, bool lang_ar) => status switch
    {
        "strong" => lang_ar
            ? $"إجابات صحيحة ومتسقة في أسئلة {topic}."
            : $"Consistent, correct answers across {topic} questions.",
        "partial" => lang_ar
            ? $"نتائج غير متسقة في {topic} — بعض الإجابات صحيحة وبعضها يعكس تفكيرًا خاطئًا."
            : $"Inconsistent results on {topic} — some correct, some incorrect reasoning.",
        _ => lang_ar
            ? $"إجابات خاطئة متكررة في {topic}، مما يشير إلى سوء فهم أساسي."
            : $"Repeated incorrect answers on {topic}, suggesting a core misunderstanding.",
    };

    public static string GapEvidence(string topic, int correct, int total, bool hasExplanation, bool lang_ar)
    {
        if (lang_ar)
        {
            var tail = hasExplanation ? "" : "، مع شروحات مقتضبة أو غير مكتملة";
            return $"تمت الإجابة بشكل صحيح على {correct} من أصل {total} سؤال(أسئلة) في {topic}{tail}.";
        }
        var tailEn = hasExplanation ? "" : ", with thin or missing explanations";
        return $"{correct} of {total} {topic} question(s) answered correctly{tailEn}.";
    }

    public static string GapSuggestion(string status, string topic, bool lang_ar) => status switch
    {
        "strong" => lang_ar
            ? $"الانتقال إلى مواد أكثر تقدمًا مرتبطة بـ {topic}."
            : $"Move on to more advanced material connected to {topic}.",
        "partial" => lang_ar
            ? $"مراجعة قسم {topic} في المادة المرفوعة وإعادة محاولة أسئلة مشابهة."
            : $"Revisit the uploaded material's section on {topic} and retry similar practice questions.",
        _ => lang_ar
            ? $"إعادة قراءة التعريفات الأساسية لـ {topic} قبل محاولة المزيد من الأسئلة حوله."
            : $"Re-read the core definitions for {topic} before attempting further questions on it.",
    };

    public static string RecommendationTitle(string status, string topic, bool lang_ar) => status switch
    {
        "weak" => lang_ar ? $"إعادة بناء أساسيات {topic}" : $"Rebuild the fundamentals of {topic}",
        "partial" => lang_ar ? $"تعزيز {topic} بتدريبات موجّهة" : $"Reinforce {topic} with targeted practice",
        _ => lang_ar ? $"تعميق {topic} بمسائل تطبيقية" : $"Deepen {topic} with applied problems",
    };

    public static string UnderstoodCorrectly(bool isCorrect, bool hasExplanation, string topic, bool lang_ar)
    {
        if (isCorrect)
            return lang_ar
                ? $"تم تحديد الإجابة الصحيحة بشكل صحيح مع فهم دورها ضمن {topic}."
                : $"Correctly identified the answer and the role it plays within {topic}.";
        if (hasExplanation)
            return lang_ar
                ? $"أظهر بعض التفكير حول {topic}، لكنه توصّل إلى استنتاج خاطئ."
                : $"Showed some reasoning about {topic}, but reached the wrong conclusion.";
        return lang_ar
            ? "لم يتم رصد دليل واضح على الفهم لهذا السؤال."
            : "No clear evidence of understanding was captured for this question.";
    }

    public static string Misunderstood(bool isCorrect, string expectedExplanation, bool lang_ar)
    {
        if (isCorrect)
            return lang_ar ? "لم يتم رصد سوء فهم جوهري لهذا السؤال." : "No major misunderstanding detected for this question.";
        return lang_ar
            ? $"الإجابة المختارة لا تطابق المفهوم المتوقع: {expectedExplanation}"
            : $"Selected answer does not match the expected concept: {expectedExplanation}";
    }

    public static string SuggestedCorrection(bool isCorrect, string expectedExplanation, bool lang_ar)
    {
        if (isCorrect)
            return lang_ar
                ? "لا حاجة لتصحيح — يمكن تجربة سؤال أصعب على نفس الموضوع."
                : "No correction needed — consider a harder follow-up question on this topic.";
        return lang_ar ? $"للمراجعة: {expectedExplanation}" : $"Review: {expectedExplanation}";
    }

    public static string ExplanationEvaluation(bool hasAnswer, bool hasExplanation, bool lang_ar)
    {
        if (!hasAnswer)
            return lang_ar ? "لم يتم تقديم شرح مكتوب." : "No written explanation was submitted.";
        if (hasExplanation)
            return lang_ar
                ? "يُظهر الشرح محاولة للتفكير؛ قارنه بالمفهوم المتوقع لتحديد الفجوات."
                : "The explanation shows reasoning effort; compare it against the expected concept for gaps.";
        return lang_ar ? "الشرح مقتضب جدًا ولا يُظهر فهمًا كافيًا." : "The explanation is too brief to demonstrate understanding.";
    }
}
