import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

/// Mirrors `client/src/components/DifficultyBadge.tsx`.
class DifficultyBadge extends StatelessWidget {
  const DifficultyBadge({super.key, required this.difficulty, required this.t});

  final String difficulty;
  final AppLocalizations t;

  @override
  Widget build(BuildContext context) {
    final Color color;
    switch (difficulty) {
      case 'easy':
        color = AppColors.success;
        break;
      case 'hard':
        color = AppColors.danger;
        break;
      default:
        color = AppColors.warning;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        t.t('common.difficulty.$difficulty'),
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: color),
      ),
    );
  }
}
