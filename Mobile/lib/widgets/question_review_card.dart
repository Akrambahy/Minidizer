import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../theme/app_colors.dart';
import 'difficulty_badge.dart';

/// Mirrors `client/src/components/QuestionReviewCard.tsx`.
class QuestionReviewCard extends StatelessWidget {
  const QuestionReviewCard({
    super.key,
    required this.question,
    required this.answer,
    required this.feedback,
    required this.t,
  });

  final Question question;
  final StudentAnswer? answer;
  final QuestionFeedback? feedback;
  final AppLocalizations t;

  Color _qualityColor(String quality) {
    switch (quality) {
      case 'strong':
        return AppColors.success;
      case 'weak':
        return AppColors.danger;
      default:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCorrect = answer?.selectedOptionId == question.correctOptionId;
    McqOption? selectedOption;
    McqOption? correctOption;
    for (final o in question.options) {
      if (o.id == answer?.selectedOptionId) selectedOption = o;
      if (o.id == question.correctOptionId) correctOption = o;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text('Q${question.number}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.slate400)),
              DifficultyBadge(difficulty: question.difficulty, t: t),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: AppColors.canvas, borderRadius: BorderRadius.circular(999)),
                child: Text(question.topic, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.slate500)),
              ),
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(isCorrect ? Icons.check_circle : Icons.cancel, size: 14, color: isCorrect ? AppColors.success : AppColors.danger),
                  const SizedBox(width: 4),
                  Text(
                    isCorrect ? t.t('analysis.correct') : t.t('analysis.incorrect'),
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: isCorrect ? AppColors.success : AppColors.danger),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(question.prompt, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.navy)),
          const SizedBox(height: 10),
          LayoutBuilder(builder: (context, constraints) {
            final isWide = constraints.maxWidth > 420;
            final studentBox = _InfoBox(
              label: t.t('analysis.studentAnswer'),
              value: selectedOption?.text ?? t.t('analysis.noAnswerSelected'),
              valueColor: isCorrect ? AppColors.success : AppColors.danger,
            );
            final correctBox = _InfoBox(
              label: t.t('analysis.correctAnswer'),
              value: correctOption?.text ?? '',
              valueColor: AppColors.navy,
            );
            if (isWide) {
              return Row(children: [Expanded(child: studentBox), const SizedBox(width: 8), Expanded(child: correctBox)]);
            }
            return Column(children: [studentBox, const SizedBox(height: 8), correctBox]);
          }),
          if (answer?.explanation.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            _InfoBox(label: t.t('analysis.studentExplanation'), value: answer!.explanation, valueColor: AppColors.slate600),
          ],
          if (feedback != null) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppColors.slate100),
            const SizedBox(height: 12),
            _LabeledLine(label: t.t('analysis.understood'), value: feedback!.understoodCorrectly),
            const SizedBox(height: 6),
            _LabeledLine(label: t.t('analysis.missed'), value: feedback!.misunderstood),
            const SizedBox(height: 6),
            _LabeledLine(label: t.t('analysis.correction'), value: feedback!.suggestedCorrection),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.slate50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.slate100),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(t.t('analysis.reasoningReview'),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.slate500)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _qualityColor(feedback!.explanationQuality).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          t.t('analysis.explanationLevels.${feedback!.explanationQuality}'),
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: _qualityColor(feedback!.explanationQuality)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(feedback!.explanationEvaluation, style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.slate600)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.label, required this.value, required this.valueColor});
  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: AppColors.canvas, borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.slate400, letterSpacing: 0.4)),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(fontSize: 13, color: valueColor)),
        ],
      ),
    );
  }
}

class _LabeledLine extends StatelessWidget {
  const _LabeledLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.slate600),
        children: [
          TextSpan(text: label, style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.navy)),
          TextSpan(text: value),
        ],
      ),
    );
  }
}
