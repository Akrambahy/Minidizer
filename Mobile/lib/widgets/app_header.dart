import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';

/// Mirrors `client/src/components/Navbar.tsx`: the MINIDIZER brand mark,
/// tagline, a 3-step progress indicator (Upload / Assessment / Analysis),
/// and the language switcher — adapted to a mobile `AppBar` plus a step
/// strip beneath it.
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({super.key, required this.t, required this.currentStep});

  final AppLocalizations t;

  /// 0 = Upload, 1 = Assessment, 2 = Analysis
  final int currentStep;

  @override
  Size get preferredSize => const Size.fromHeight(96);

  @override
  Widget build(BuildContext context) {
    final steps = [
      t.t('common.steps.upload'),
      t.t('common.steps.assessment'),
      t.t('common.steps.analysis'),
    ];

    return SafeArea(
      child: Container(
        color: AppColors.beige,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: AppColors.bgPaper,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.beigeBorder),
                  ),
                  child: Image.asset('assets/images/minidizer-mark.png', fit: BoxFit.contain),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('MINIDIZER',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.navy, letterSpacing: 0.6)),
                      Text(t.t('common.appTagline'),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.slate500)),
                    ],
                  ),
                ),
                const _LanguageSwitcher(),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: List.generate(steps.length, (index) {
                final active = index == currentStep;
                final complete = index < currentStep;
                return Expanded(
                  child: Container(
                    margin: EdgeInsets.only(right: index < steps.length - 1 ? 6 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: active ? AppColors.navy : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('0${index + 1}',
                            style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: active ? const Color(0xFFFFB477) : AppColors.warning)),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            steps[index],
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: active ? Colors.white : (complete ? AppColors.navy : AppColors.slate400),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageSwitcher extends StatelessWidget {
  const _LanguageSwitcher();

  static const _labels = {'en': 'EN', 'ar': 'AR'};

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.slate200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: appState.language,
          icon: const Icon(Icons.language, size: 14, color: AppColors.slate500),
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.slate600),
          items: _labels.entries
              .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
              .toList(),
          onChanged: (value) {
            if (value != null) context.read<AppState>().setLanguage(value);
          },
        ),
      ),
    );
  }
}
