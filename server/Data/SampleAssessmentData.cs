using EduAnalyzer.Api.Models;

namespace EduAnalyzer.Api.Data;

/// <summary>
/// Deterministic sample content used when no real AI provider is configured,
/// so the full product journey works end to end for demos. One parallel
/// biology assessment is provided per supported UI language.
/// </summary>
public static class SampleAssessmentData
{
    public static Assessment Build(string language, string fileName)
    {
        return language == "ar" ? BuildArabic(fileName) : BuildEnglish(fileName);
    }

    private static Question Q(
        int number, string topic, string difficulty, string prompt,
        string[] options, int correctIndex, string expectedExplanation)
    {
        var ids = new[] { "a", "b", "c", "d" };
        return new Question
        {
            Id = $"q{number}",
            Number = number,
            Topic = topic,
            Difficulty = difficulty,
            Prompt = prompt,
            Options = options.Select((text, i) => new McqOption { Id = ids[i], Text = text }).ToList(),
            CorrectOptionId = ids[correctIndex],
            ExpectedExplanation = expectedExplanation,
        };
    }

    private static Assessment BuildEnglish(string fileName)
    {
        var topics = new List<string> { "Cellular Respiration", "Photosynthesis", "Enzyme Function", "Cell Membrane Transport" };

        var questions = new List<Question>
        {
            Q(1, "Cellular Respiration", "easy",
                "What is the primary product of cellular respiration that cells use for energy?",
                new[] { "Glucose", "ATP", "Oxygen", "Carbon dioxide" }, 1,
                "ATP (adenosine triphosphate) is the direct energy currency produced and used by cells."),
            Q(2, "Cellular Respiration", "medium",
                "Which stage of cellular respiration produces the most ATP?",
                new[] { "Glycolysis", "Krebs cycle", "Electron transport chain", "Fermentation" }, 2,
                "The electron transport chain generates the majority of ATP through oxidative phosphorylation."),
            Q(3, "Photosynthesis", "easy",
                "Where in the plant cell does photosynthesis take place?",
                new[] { "Mitochondria", "Nucleus", "Chloroplast", "Golgi apparatus" }, 2,
                "Chloroplasts contain chlorophyll and the machinery needed to capture light energy."),
            Q(4, "Photosynthesis", "medium",
                "What are the two main products of the light-dependent reactions?",
                new[] { "Glucose and CO2", "ATP and NADPH", "Water and oxygen only", "Pyruvate and ATP" }, 1,
                "The light-dependent reactions convert light energy into chemical energy stored in ATP and NADPH."),
            Q(5, "Photosynthesis", "hard",
                "Why does photosynthesis slow down at very high temperatures?",
                new[] { "Chlorophyll stops absorbing light", "Enzymes involved begin to denature", "CO2 becomes unavailable", "The plant stops producing water" }, 1,
                "High temperatures disrupt enzyme structure, reducing the efficiency of the reactions they catalyze."),
            Q(6, "Enzyme Function", "medium",
                "What best describes the role of an enzyme in a biochemical reaction?",
                new[] { "It is consumed by the reaction", "It changes the products formed", "It lowers the activation energy required", "It increases the energy released permanently" }, 2,
                "Enzymes act as catalysts, lowering the activation energy needed without being consumed."),
            Q(7, "Enzyme Function", "hard",
                "A competitive inhibitor affects enzyme activity by:",
                new[] { "Binding permanently to the active site", "Changing the enzyme shape irreversibly", "Competing with the substrate for the active site", "Increasing the reaction rate" }, 2,
                "Competitive inhibitors resemble the substrate and compete for binding at the active site."),
            Q(8, "Cell Membrane Transport", "easy",
                "Which process describes the movement of water across a semi-permeable membrane?",
                new[] { "Diffusion", "Osmosis", "Active transport", "Endocytosis" }, 1,
                "Osmosis is the diffusion of water specifically, moving toward areas of higher solute concentration."),
            Q(9, "Cell Membrane Transport", "medium",
                "Active transport differs from passive transport because it:",
                new[] { "Moves molecules down their concentration gradient", "Requires no membrane proteins", "Requires energy (ATP) to move molecules against a gradient", "Only occurs in plant cells" }, 2,
                "Active transport uses ATP to move substances against their concentration gradient."),
            Q(10, "Cell Membrane Transport", "hard",
                "Why might a cell placed in a hypertonic solution shrink?",
                new[] { "Water moves into the cell", "Water moves out of the cell toward the higher solute concentration outside", "Solutes move into the cell", "The membrane becomes more permeable to proteins" }, 1,
                "In a hypertonic environment, water leaves the cell by osmosis, causing it to shrink (crenation)."),
        };

        return new Assessment
        {
            Id = $"assessment-{DateTimeOffset.UtcNow.ToUnixTimeMilliseconds()}",
            Title = "Cell Biology: Energy & Transport",
            SourceFileName = fileName,
            Language = "en",
            Topics = topics,
            Questions = questions,
            CreatedAt = DateTime.UtcNow.ToString("o"),
        };
    }

    private static Assessment BuildArabic(string fileName)
    {
        var topics = new List<string> { "التنفس الخلوي", "البناء الضوئي", "وظيفة الإنزيمات", "النقل عبر غشاء الخلية" };

        var questions = new List<Question>
        {
            Q(1, "التنفس الخلوي", "easy",
                "ما هو الناتج الأساسي للتنفس الخلوي الذي تستخدمه الخلايا للحصول على الطاقة؟",
                new[] { "الجلوكوز", "ATP", "الأكسجين", "ثاني أكسيد الكربون" }, 1,
                "جزيء ATP (أدينوسين ثلاثي الفوسفات) هو عملة الطاقة المباشرة التي تنتجها الخلايا وتستخدمها."),
            Q(2, "التنفس الخلوي", "medium",
                "أي مرحلة من مراحل التنفس الخلوي تنتج أكبر كمية من ATP؟",
                new[] { "التحلل السكري", "دورة كريبس", "سلسلة نقل الإلكترون", "التخمر" }, 2,
                "تنتج سلسلة نقل الإلكترون معظم ATP من خلال الفسفرة التأكسدية."),
            Q(3, "البناء الضوئي", "easy",
                "في أي عضية من عضيات الخلية النباتية تحدث عملية البناء الضوئي؟",
                new[] { "الميتوكوندريا", "النواة", "البلاستيدة الخضراء", "جهاز جولجي" }, 2,
                "تحتوي البلاستيدات الخضراء على الكلوروفيل والآليات اللازمة لالتقاط طاقة الضوء."),
            Q(4, "البناء الضوئي", "medium",
                "ما هما الناتجان الرئيسيان للتفاعلات الضوئية؟",
                new[] { "الجلوكوز وثاني أكسيد الكربون", "ATP و NADPH", "الماء والأكسجين فقط", "البيروفات و ATP" }, 1,
                "تحوّل التفاعلات الضوئية طاقة الضوء إلى طاقة كيميائية مخزّنة في ATP و NADPH."),
            Q(5, "البناء الضوئي", "hard",
                "لماذا يتباطأ البناء الضوئي عند درجات الحرارة المرتفعة جدًا؟",
                new[] { "يتوقف الكلوروفيل عن امتصاص الضوء", "تبدأ الإنزيمات المشاركة في التمسخ", "يصبح ثاني أكسيد الكربون غير متاح", "يتوقف النبات عن إنتاج الماء" }, 1,
                "ترفع درجات الحرارة المرتفعة من اضطراب بنية الإنزيمات، مما يقلل من كفاءة التفاعلات التي تحفزها."),
            Q(6, "وظيفة الإنزيمات", "medium",
                "أي وصف أفضل لدور الإنزيم في تفاعل كيميائي حيوي؟",
                new[] { "يُستهلك بواسطة التفاعل", "يغيّر النواتج المتكوّنة", "يخفّض طاقة التنشيط اللازمة", "يزيد الطاقة المنطلقة بشكل دائم" }, 2,
                "تعمل الإنزيمات كعوامل حفازة، فتخفّض طاقة التنشيط اللازمة دون أن تُستهلك."),
            Q(7, "وظيفة الإنزيمات", "hard",
                "يؤثر المثبط التنافسي على نشاط الإنزيم من خلال:",
                new[] { "الارتباط الدائم بالموقع الفعّال", "تغيير شكل الإنزيم بشكل لا رجعة فيه", "منافسة الركيزة على الموقع الفعّال", "زيادة سرعة التفاعل" }, 2,
                "تشبه المثبطات التنافسية الركيزة وتتنافس معها على الارتباط بالموقع الفعّال."),
            Q(8, "النقل عبر غشاء الخلية", "easy",
                "أي عملية تصف حركة الماء عبر غشاء شبه منفذ؟",
                new[] { "الانتشار", "الأسموزية", "النقل النشط", "الالتهام الخلوي" }, 1,
                "الأسموزية هي انتشار الماء تحديدًا، باتجاه المناطق ذات التركيز الأعلى للمذاب."),
            Q(9, "النقل عبر غشاء الخلية", "medium",
                "يختلف النقل النشط عن النقل السلبي لأنه:",
                new[] { "ينقل الجزيئات باتجاه مدرج التركيز", "لا يتطلب بروتينات غشائية", "يتطلب طاقة (ATP) لنقل الجزيئات عكس مدرج التركيز", "يحدث فقط في الخلايا النباتية" }, 2,
                "يستخدم النقل النشط ATP لنقل المواد عكس مدرج تركيزها."),
            Q(10, "النقل عبر غشاء الخلية", "hard",
                "لماذا قد تنكمش الخلية الموضوعة في محلول مفرط التوتر؟",
                new[] { "يتحرك الماء إلى داخل الخلية", "يتحرك الماء خارج الخلية باتجاه التركيز الأعلى للمذاب في الخارج", "تتحرك المذابات إلى داخل الخلية", "يصبح الغشاء أكثر نفاذية للبروتينات" }, 1,
                "في بيئة مفرطة التوتر، يغادر الماء الخلية بالأسموزية، مما يؤدي إلى انكماشها."),
        };

        return new Assessment
        {
            Id = $"assessment-{DateTimeOffset.UtcNow.ToUnixTimeMilliseconds()}",
            Title = "علم الأحياء الخلوي: الطاقة والنقل",
            SourceFileName = fileName,
            Language = "ar",
            Topics = topics,
            Questions = questions,
            CreatedAt = DateTime.UtcNow.ToString("o"),
        };
    }
}
