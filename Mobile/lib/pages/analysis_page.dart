import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_header.dart';
import '../widgets/hex_radar_chart.dart';
import '../widgets/knowledge_gap_card.dart';
import '../widgets/question_review_card.dart';
import '../widgets/recommendation_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/state_placeholders.dart';
import 'upload_page.dart';

/// Mirrors `client/src/pages/AnalysisPage.tsx`: the learning-analysis
/// dashboard — overall score, 5-stat performance summary, six-axis radar,
/// knowledge gaps, recommendations, and a question-by-question review.
class AnalysisPage extends StatelessWidget {
  const AnalysisPage({super.key, required this.t, required this.assessmentId});

  final AppLocalizations t;
  final String assessmentId;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final assessment = appState.assessment;
    final analysis = appState.analysis;

    if (assessment == null || analysis == null || assessment.id != assessmentId) {
      return Scaffold(
        appBar: AppHeader(t: t, currentStep: 2),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: EmptyState(
              icon: Icons.bar_chart_outlined,
              title: t.t('analysis.noAnalysisTitle'),
              description: t.t('analysis.noAnalysisDesc'),
              actionLabel: t.t('assessment.goToUpload'),
              onAction: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => UploadPage(t: t)),
                (route) => false,
              ),
            ),
          ),
        ),
      );
    }

    final answerMap = {for (final a in appState.answers) a.questionId: a};
    final total = assessment.questions.length;
    final correct = assessment.questions.where((q) => answerMap[q.id]?.selectedOptionId == q.correctOptionId).length;
    final answered = assessment.questions.where((q) => answerMap[q.id]?.selectedOptionId != null).length;
    final gaps = analysis.knowledgeGaps;
    final recommendations = analysis.recommendations;
    final feedback = analysis.questionFeedback;
    final score = analysis.overallScore.clamp(0, 100);

    return Scaffold(
      appBar: AppHeader(t: t, currentStep: 2),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.brandOrange.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.brandOrange.withOpacity(0.15)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.auto_awesome, size: 12, color: AppColors.warning),
                        const SizedBox(width: 5),
                        Text(t.t('analysis.generatedBy'),
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.warning)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(t.t('analysis.stepLabel'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.warning)),
              const SizedBox(height: 2),
              Text(t.t('analysis.title'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.navy)),
              const SizedBox(height: 4),
              Text(
                t.t('analysis.basedOn', {'title': assessment.title, 'file': assessment.sourceFileName}),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: AppColors.slate500),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await context.read<AppState>().reset();
                    if (!context.mounted) return;
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => UploadPage(t: t)),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.upload_outlined, size: 16),
                  label: Text(t.t('analysis.newAssessment')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.slate600,
                    side: const BorderSide(color: AppColors.slate200),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // --- Score hero -----------------------------------------------
              Container(
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.t('analysis.overallScore'), style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.7))),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('$score', style: const TextStyle(fontSize: 56, fontWeight: FontWeight.bold, color: Colors.white, height: 1)),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6, left: 4),
                          child: Text('/ 100', style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.6))),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: score / 100,
                        minHeight: 8,
                        backgroundColor: Colors.white.withOpacity(0.15),
                        valueColor: const AlwaysStoppedAnimation(AppColors.brandOrange),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(t.t('analysis.scoreContext'),
                        style: TextStyle(fontSize: 12, height: 1.5, color: Colors.white.withOpacity(0.65))),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _MiniStat(label: t.t('analysis.questionsAnswered'), value: '$answered', total: '$total')),
                  const SizedBox(width: 10),
                  Expanded(child: _MiniStat(label: t.t('analysis.correctAnswers'), value: '$correct', total: '$total')),
                  const SizedBox(width: 10),
                  Expanded(child: _MiniStat(label: t.t('analysis.mcqAccuracy'), value: '${analysis.mcqAccuracy}', total: '%')),
                ],
              ),

              const SizedBox(height: 26),
              Text(t.t('analysis.performanceSummary'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.navy)),
              const SizedBox(height: 4),
              Text(t.t('analysis.scoreContext'), style: const TextStyle(fontSize: 12, color: AppColors.slate400)),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.35,
                children: [
                  StatCard(label: t.t('analysis.mcqAccuracy'), value: analysis.mcqAccuracy, icon: Icons.check_box_outlined),
                  StatCard(label: t.t('analysis.conceptualUnderstanding'), value: analysis.conceptualUnderstanding, icon: Icons.track_changes_outlined),
                  StatCard(label: t.t('analysis.criticalThinking'), value: analysis.criticalThinking, icon: Icons.lightbulb_outline),
                  StatCard(label: t.t('analysis.explanationQuality'), value: analysis.explanationQuality, icon: Icons.chat_bubble_outline),
                  StatCard(label: t.t('analysis.knowledgeRetention'), value: analysis.knowledgeRetention, icon: Icons.history),
                ],
              ),

              const SizedBox(height: 26),
              HexRadarChart(data: analysis.radar, t: t),
              const SizedBox(height: 6),
              Text(t.t('analysis.radarNote'), style: const TextStyle(fontSize: 11, height: 1.4, color: AppColors.slate400)),

              const SizedBox(height: 26),
              Text(t.t('analysis.gapsTitle'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.navy)),
              const SizedBox(height: 4),
              Text(t.t('analysis.gapsSubtitle'), style: const TextStyle(fontSize: 13, color: AppColors.slate500)),
              const SizedBox(height: 12),
              if (gaps.isNotEmpty)
                Column(
                  children: [
                    for (final gap in gaps) ...[
                      KnowledgeGapCard(gap: gap, t: t),
                      const SizedBox(height: 10),
                    ],
                  ],
                )
              else
                _DashedEmpty(text: t.t('analysis.noGaps')),

              const SizedBox(height: 22),
              Text(t.t('analysis.recsTitle'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.navy)),
              const SizedBox(height: 4),
              Text(t.t('analysis.recsSubtitle'), style: const TextStyle(fontSize: 13, color: AppColors.slate500)),
              const SizedBox(height: 12),
              if (recommendations.isNotEmpty)
                Column(
                  children: [
                    for (final rec in recommendations) ...[
                      RecommendationCard(rec: rec),
                      const SizedBox(height: 10),
                    ],
                  ],
                )
              else
                _DashedEmpty(text: t.t('analysis.noRecommendations')),

              const SizedBox(height: 22),
              Text(t.t('analysis.reviewTitle'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.navy)),
              const SizedBox(height: 4),
              Text(t.t('analysis.reviewSubtitle'), style: const TextStyle(fontSize: 13, color: AppColors.slate500)),
              const SizedBox(height: 12),
              Column(
                children: [
                  for (final question in assessment.questions) ...[
                    QuestionReviewCard(
                      question: question,
                      answer: answerMap[question.id],
                      feedback: feedback[question.id],
                      t: t,
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value, required this.total});
  final String label;
  final String value;
  final String total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: AppColors.slate400)),
          const SizedBox(height: 6),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(text: value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.navy)),
                TextSpan(text: ' $total', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.slate400)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedEmpty extends StatelessWidget {
  const _DashedEmpty({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slate300),
      ),
      child: Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.slate500)),
    );
  }
}
