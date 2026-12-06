import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../theme/app_colors.dart';

/// Mirrors `client/src/components/KnowledgeGapCard.tsx`.
class KnowledgeGapCard extends StatelessWidget {
  const KnowledgeGapCard({super.key, required this.gap, required this.t});

  final KnowledgeGap gap;
  final AppLocalizations t;

  (IconData, Color) _statusConfig(String status) {
    switch (status) {
      case 'strong':
        return (Icons.check_circle, AppColors.success);
      case 'weak':
        return (Icons.cancel, AppColors.danger);
      default:
        return (Icons.warning_amber_rounded, AppColors.warning);
    }
  }

  Color _severityColor(String severity) {
    switch (severity) {
      case 'low':
        return AppColors.success;
      case 'high':
        return AppColors.danger;
      default:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _statusConfig(gap.status);
    final severityColor = _severityColor(gap.severity);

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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(gap.topic,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.navy)),
                    Text(t.t('analysis.status.${gap.status}'),
                        style: const TextStyle(fontSize: 12, color: AppColors.slate400)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: severityColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  t.t('analysis.severitySuffix', {'level': t.t('analysis.severity.${gap.severity}')}),
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: severityColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(gap.problem, style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.slate600)),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: AppColors.canvas, borderRadius: BorderRadius.circular(8)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.t('analysis.evidence'),
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.slate400, letterSpacing: 0.4)),
                const SizedBox(height: 2),
                Text(gap.evidence, style: const TextStyle(fontSize: 13, color: AppColors.slate600)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.slate100),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 13, color: AppColors.slate600),
              children: [
                TextSpan(
                    text: t.t('analysis.suggested'),
                    style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.navy)),
                TextSpan(text: gap.suggestion),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
