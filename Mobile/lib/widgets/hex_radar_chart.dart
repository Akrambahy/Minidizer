import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../theme/app_colors.dart';

/// Mirrors `client/src/components/HexRadarChart.tsx` (the Recharts
/// `RadarChart`), rendered here with `fl_chart`'s `RadarChart`.
class HexRadarChart extends StatelessWidget {
  const HexRadarChart({super.key, required this.data, required this.t});

  final List<RadarDimension> data;
  final AppLocalizations t;

  @override
  Widget build(BuildContext context) {
    final chartData = data.length > 6 ? data.sublist(0, 6) : data;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(t.t('analysis.radarTitle'),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.navy)),
              ),
              Text(t.t('analysis.radarSubtitle'),
                  style: const TextStyle(fontSize: 11, color: AppColors.slate400)),
            ],
          ),
          const SizedBox(height: 4),
          Text(t.t('analysis.radarDescription'),
              style: const TextStyle(fontSize: 13, color: AppColors.slate400)),
          const SizedBox(height: 16),
          SizedBox(
            height: 320,
            child: chartData.length >= 3
                ? RadarChart(
                    RadarChartData(
                      radarShape: RadarShape.polygon,
                      tickCount: 4,
                      ticksTextStyle: const TextStyle(color: AppColors.slate400, fontSize: 9),
                      radarBorderData: const BorderSide(color: AppColors.beigeBorder),
                      gridBorderData: const BorderSide(color: AppColors.beigeBorder, width: 1),
                      radarBackgroundColor: Colors.transparent,
                      titlePositionPercentageOffset: 0.18,
                      titleTextStyle: const TextStyle(color: AppColors.navy, fontSize: 11, fontWeight: FontWeight.w500),
                      getTitle: (index, angle) {
                        final label = index < chartData.length ? chartData[index].dimension : '';
                        return RadarChartTitle(text: label, angle: angle);
                      },
                      dataSets: [
                        RadarDataSet(
                          dataEntries: chartData.map((d) => RadarEntry(value: d.score.toDouble())).toList(),
                          borderColor: AppColors.navy,
                          borderWidth: 2,
                          fillColor: AppColors.brandOrange.withOpacity(0.2),
                          entryRadius: 3,
                        ),
                      ],
                    ),
                  )
                : const Center(child: Text('—', style: TextStyle(color: AppColors.slate400))),
          ),
        ],
      ),
    );
  }
}
