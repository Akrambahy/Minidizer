// Mirrors `client/src/types/index.ts` field-for-field. The backend
// (ASP.NET Core, System.Text.Json default camelCase policy) serializes with
// the same property names, so these models talk to the existing API
// unchanged.

class McqOption {
  final String id;
  final String text;

  McqOption({required this.id, required this.text});

  factory McqOption.fromJson(Map<String, dynamic> json) => McqOption(
        id: json['id'] as String? ?? '',
        text: json['text'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {'id': id, 'text': text};
}

/// "easy" | "medium" | "hard"
typedef Difficulty = String;

class Question {
  final String id;
  final int number;
  final String topic;
  final Difficulty difficulty;
  final String prompt;
  final List<McqOption> options;
  final String correctOptionId;
  final String expectedExplanation;

  Question({
    required this.id,
    required this.number,
    required this.topic,
    required this.difficulty,
    required this.prompt,
    required this.options,
    required this.correctOptionId,
    required this.expectedExplanation,
  });

  factory Question.fromJson(Map<String, dynamic> json) => Question(
        id: json['id'] as String? ?? '',
        number: (json['number'] as num?)?.toInt() ?? 0,
        topic: json['topic'] as String? ?? '',
        difficulty: json['difficulty'] as String? ?? 'medium',
        prompt: json['prompt'] as String? ?? '',
        options: (json['options'] as List<dynamic>? ?? [])
            .map((o) => McqOption.fromJson(o as Map<String, dynamic>))
            .toList(),
        correctOptionId: json['correctOptionId'] as String? ?? '',
        expectedExplanation: json['expectedExplanation'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'number': number,
        'topic': topic,
        'difficulty': difficulty,
        'prompt': prompt,
        'options': options.map((o) => o.toJson()).toList(),
        'correctOptionId': correctOptionId,
        'expectedExplanation': expectedExplanation,
      };
}

/// "en" | "ar"
typedef UILanguage = String;

class Assessment {
  final String id;
  final String title;
  final String sourceFileName;
  final UILanguage language;
  final List<String> topics;
  final List<Question> questions;
  final String createdAt;

  Assessment({
    required this.id,
    required this.title,
    required this.sourceFileName,
    required this.language,
    required this.topics,
    required this.questions,
    required this.createdAt,
  });

  factory Assessment.fromJson(Map<String, dynamic> json) => Assessment(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        sourceFileName: json['sourceFileName'] as String? ?? '',
        language: json['language'] as String? ?? 'en',
        topics: (json['topics'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
        questions: (json['questions'] as List<dynamic>? ?? [])
            .map((q) => Question.fromJson(q as Map<String, dynamic>))
            .toList(),
        createdAt: json['createdAt'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'sourceFileName': sourceFileName,
        'language': language,
        'topics': topics,
        'questions': questions.map((q) => q.toJson()).toList(),
        'createdAt': createdAt,
      };
}

class StudentAnswer {
  final String questionId;
  final String? selectedOptionId;
  final String explanation;

  StudentAnswer({
    required this.questionId,
    this.selectedOptionId,
    this.explanation = '',
  });

  StudentAnswer copyWith({String? selectedOptionId, String? explanation}) => StudentAnswer(
        questionId: questionId,
        selectedOptionId: selectedOptionId ?? this.selectedOptionId,
        explanation: explanation ?? this.explanation,
      );

  factory StudentAnswer.fromJson(Map<String, dynamic> json) => StudentAnswer(
        questionId: json['questionId'] as String? ?? '',
        selectedOptionId: json['selectedOptionId'] as String?,
        explanation: json['explanation'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'questionId': questionId,
        'selectedOptionId': selectedOptionId,
        'explanation': explanation,
      };
}

class RadarDimension {
  final String dimension;
  final int score;

  RadarDimension({required this.dimension, required this.score});

  factory RadarDimension.fromJson(Map<String, dynamic> json) => RadarDimension(
        dimension: json['dimension'] as String? ?? '',
        score: (json['score'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {'dimension': dimension, 'score': score};
}

/// "low" | "medium" | "high"
typedef Severity = String;

class KnowledgeGap {
  final String topic;

  /// "strong" | "partial" | "weak"
  final String status;
  final String problem;
  final String evidence;
  final Severity severity;
  final String suggestion;

  KnowledgeGap({
    required this.topic,
    required this.status,
    required this.problem,
    required this.evidence,
    required this.severity,
    required this.suggestion,
  });

  factory KnowledgeGap.fromJson(Map<String, dynamic> json) => KnowledgeGap(
        topic: json['topic'] as String? ?? '',
        status: json['status'] as String? ?? 'partial',
        problem: json['problem'] as String? ?? '',
        evidence: json['evidence'] as String? ?? '',
        severity: json['severity'] as String? ?? 'medium',
        suggestion: json['suggestion'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'topic': topic,
        'status': status,
        'problem': problem,
        'evidence': evidence,
        'severity': severity,
        'suggestion': suggestion,
      };
}

class Recommendation {
  final int priority;
  final String title;
  final String description;
  final String relatedTopic;

  Recommendation({
    required this.priority,
    required this.title,
    required this.description,
    required this.relatedTopic,
  });

  factory Recommendation.fromJson(Map<String, dynamic> json) => Recommendation(
        priority: (json['priority'] as num?)?.toInt() ?? 0,
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        relatedTopic: json['relatedTopic'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'priority': priority,
        'title': title,
        'description': description,
        'relatedTopic': relatedTopic,
      };
}

class QuestionFeedback {
  final String questionId;
  final String understoodCorrectly;
  final String misunderstood;
  final String suggestedCorrection;
  final String explanationEvaluation;

  /// "strong" | "adequate" | "weak"
  final String explanationQuality;

  QuestionFeedback({
    required this.questionId,
    required this.understoodCorrectly,
    required this.misunderstood,
    required this.suggestedCorrection,
    required this.explanationEvaluation,
    required this.explanationQuality,
  });

  factory QuestionFeedback.fromJson(Map<String, dynamic> json) => QuestionFeedback(
        questionId: json['questionId'] as String? ?? '',
        understoodCorrectly: json['understoodCorrectly'] as String? ?? '',
        misunderstood: json['misunderstood'] as String? ?? '',
        suggestedCorrection: json['suggestedCorrection'] as String? ?? '',
        explanationEvaluation: json['explanationEvaluation'] as String? ?? '',
        explanationQuality: json['explanationQuality'] as String? ?? 'adequate',
      );

  Map<String, dynamic> toJson() => {
        'questionId': questionId,
        'understoodCorrectly': understoodCorrectly,
        'misunderstood': misunderstood,
        'suggestedCorrection': suggestedCorrection,
        'explanationEvaluation': explanationEvaluation,
        'explanationQuality': explanationQuality,
      };
}

class AnalysisResult {
  final String assessmentId;
  final int overallScore;
  final int mcqAccuracy;
  final int conceptualUnderstanding;
  final int criticalThinking;
  final int explanationQuality;
  final int knowledgeRetention;
  final List<RadarDimension> radar;
  final List<KnowledgeGap> knowledgeGaps;
  final List<Recommendation> recommendations;
  final Map<String, QuestionFeedback> questionFeedback;
  final String analyzedAt;

  AnalysisResult({
    required this.assessmentId,
    required this.overallScore,
    required this.mcqAccuracy,
    required this.conceptualUnderstanding,
    required this.criticalThinking,
    required this.explanationQuality,
    required this.knowledgeRetention,
    required this.radar,
    required this.knowledgeGaps,
    required this.recommendations,
    required this.questionFeedback,
    required this.analyzedAt,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json) => AnalysisResult(
        assessmentId: json['assessmentId'] as String? ?? '',
        overallScore: (json['overallScore'] as num?)?.toInt() ?? 0,
        mcqAccuracy: (json['mcqAccuracy'] as num?)?.toInt() ?? 0,
        conceptualUnderstanding: (json['conceptualUnderstanding'] as num?)?.toInt() ?? 0,
        criticalThinking: (json['criticalThinking'] as num?)?.toInt() ?? 0,
        explanationQuality: (json['explanationQuality'] as num?)?.toInt() ?? 0,
        knowledgeRetention: (json['knowledgeRetention'] as num?)?.toInt() ?? 0,
        radar: (json['radar'] as List<dynamic>? ?? [])
            .map((r) => RadarDimension.fromJson(r as Map<String, dynamic>))
            .toList(),
        knowledgeGaps: (json['knowledgeGaps'] as List<dynamic>? ?? [])
            .map((g) => KnowledgeGap.fromJson(g as Map<String, dynamic>))
            .toList(),
        recommendations: (json['recommendations'] as List<dynamic>? ?? [])
            .map((r) => Recommendation.fromJson(r as Map<String, dynamic>))
            .toList(),
        questionFeedback: (json['questionFeedback'] as Map<String, dynamic>? ?? {}).map(
          (key, value) => MapEntry(key, QuestionFeedback.fromJson(value as Map<String, dynamic>)),
        ),
        analyzedAt: json['analyzedAt'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'assessmentId': assessmentId,
        'overallScore': overallScore,
        'mcqAccuracy': mcqAccuracy,
        'conceptualUnderstanding': conceptualUnderstanding,
        'criticalThinking': criticalThinking,
        'explanationQuality': explanationQuality,
        'knowledgeRetention': knowledgeRetention,
        'radar': radar.map((r) => r.toJson()).toList(),
        'knowledgeGaps': knowledgeGaps.map((g) => g.toJson()).toList(),
        'recommendations': recommendations.map((r) => r.toJson()).toList(),
        'questionFeedback': questionFeedback.map((key, value) => MapEntry(key, value.toJson())),
        'analyzedAt': analyzedAt,
      };
}
