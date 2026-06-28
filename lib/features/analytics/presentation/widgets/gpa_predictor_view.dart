import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../widgets/glass_card.dart';
import '../../domain/models/grade_record.dart';
import '../providers/analytics_provider.dart';

class GpaPredictorView extends ConsumerWidget {
  const GpaPredictorView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grades = ref.watch(analyticsProvider);
    final notifier = ref.read(analyticsProvider.notifier);

    final currentGpa = notifier.currentSemesterGpa;
    final targetGpa = notifier.targetSemesterGpa;
    final historicalSemesters = notifier.getHistoricalGpas();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildGpaStatsCard(currentGpa, targetGpa),
        const SizedBox(height: 20),
        _buildTrendChartCard(historicalSemesters),
        const SizedBox(height: 24),
        Text('GRADE SIMULATOR', style: AppTypography.titleMedium.copyWith(color: AppColors.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        _buildGradesList(context, ref, grades, notifier),
      ],
    );
  }

  Widget _buildGpaStatsCard(double current, double target) {
    return GlassCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            children: [
              const Text('Current SGPA', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 6),
              Text(
                current.toStringAsFixed(2),
                style: AppTypography.statsText.copyWith(color: AppColors.electricBlue),
              ),
            ],
          ),
          Container(width: 1, height: 40, color: Colors.white10),
          Column(
            children: [
              const Text('Target SGPA', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 6),
              Text(
                target.toStringAsFixed(2),
                style: AppTypography.statsText.copyWith(color: AppColors.cyberCyan),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrendChartCard(List<double> data) {
    return GlassCard(
      height: 180,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('CGPA Trend over Semesters', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 16),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (val, meta) => Text(
                        val.toStringAsFixed(1),
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, meta) {
                        if (val < 0 || val >= data.length) return const SizedBox.shrink();
                        return Text(
                          'Sem ${val.toInt() + 1}',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: 3,
                minY: 2.5,
                maxY: 4.0,
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(data.length, (i) => FlSpot(i.toDouble(), data[i])),
                    isCurved: true,
                    color: AppColors.electricBlue,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.electricBlue.withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradesList(BuildContext context, WidgetRef ref, List<GradeRecord> grades, AnalyticsNotifier notifier) {
    final availableGrades = ['A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'D', 'F'];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: grades.length,
      itemBuilder: (context, idx) {
        final g = grades[idx];

        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: GlassCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(g.courseName, style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold)),
                      Text('${g.courseCode} • ${g.credits} Credits', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Actual Grade dropdown
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Grade', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
                    DropdownButton<String>(
                      value: g.grade,
                      dropdownColor: AppColors.backgroundGradEnd,
                      underline: const SizedBox.shrink(),
                      style: const TextStyle(color: AppColors.electricBlue, fontWeight: FontWeight.bold, fontSize: 14),
                      items: availableGrades.map((gStr) {
                        return DropdownMenuItem(value: gStr, child: Text(gStr));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) notifier.updateGrade(g.id, grade: val);
                      },
                    ),
                  ],
                ),
                const SizedBox(width: 20),
                // Target Grade dropdown
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Target', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
                    DropdownButton<String>(
                      value: g.targetGrade,
                      dropdownColor: AppColors.backgroundGradEnd,
                      underline: const SizedBox.shrink(),
                      style: const TextStyle(color: AppColors.cyberCyan, fontWeight: FontWeight.bold, fontSize: 14),
                      items: availableGrades.map((gStr) {
                        return DropdownMenuItem(value: gStr, child: Text(gStr));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) notifier.updateGrade(g.id, targetGrade: val);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
