import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../providers/vitals_provider.dart';

class VitalsChart extends ConsumerStatefulWidget {
  const VitalsChart({super.key});

  @override
  ConsumerState<VitalsChart> createState() => _VitalsChartState();
}

class _VitalsChartState extends ConsumerState<VitalsChart> {
  int _selectedMetric = 0; // 0: Heart Rate, 1: Blood Pressure

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final weeklyVitals = ref.watch(weeklyVitalsProvider);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardBackgroundDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          // Metric selector
          Row(
            children: [
              _MetricTab(
                label: 'Heart Rate',
                isSelected: _selectedMetric == 0,
                color: AppColors.heartRate,
                onTap: () => setState(() => _selectedMetric = 0),
              ),
              const SizedBox(width: 8),
              _MetricTab(
                label: 'Blood Pressure',
                isSelected: _selectedMetric == 1,
                color: AppColors.bloodPressure,
                onTap: () => setState(() => _selectedMetric = 1),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Chart
          SizedBox(
            height: 180,
            child: weeklyVitals.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.show_chart_rounded,
                          size: 48,
                          color: AppColors.textTertiary.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No data for this week',
                          style: TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : _selectedMetric == 0
                    ? _buildHeartRateChart(weeklyVitals, isDark)
                    : _buildBloodPressureChart(weeklyVitals, isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildHeartRateChart(List<dynamic> vitals, bool isDark) {
    final heartRateData = vitals
        .where((v) => v.heartRate != null)
        .map((v) => FlSpot(
              v.recordedAt.millisecondsSinceEpoch.toDouble(),
              v.heartRate!.toDouble(),
            ))
        .toList();

    if (heartRateData.isEmpty) {
      return Center(
        child: Text(
          'No heart rate data',
          style: TextStyle(color: AppColors.textTertiary),
        ),
      );
    }

    heartRateData.sort((a, b) => a.x.compareTo(b.x));

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 20,
          getDrawingHorizontalLine: (value) => FlLine(
            color: isDark
                ? AppColors.borderDark.withValues(alpha: 0.5)
                : AppColors.border.withValues(alpha: 0.5),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: 20,
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 11,
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              interval: 86400000, // 1 day in milliseconds
              getTitlesWidget: (value, meta) {
                final date = DateTime.fromMillisecondsSinceEpoch(value.toInt());
                return Text(
                  DateFormat('E').format(date),
                  style: TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 11,
                  ),
                );
              },
            ),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: heartRateData,
            isCurved: true,
            curveSmoothness: 0.3,
            color: AppColors.heartRate,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) =>
                  FlDotCirclePainter(
                radius: 4,
                color: AppColors.heartRate,
                strokeWidth: 2,
                strokeColor: Colors.white,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.heartRate.withValues(alpha: 0.3),
                  AppColors.heartRate.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.secondary,
            tooltipRoundedRadius: 8,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                return LineTooltipItem(
                  '${spot.y.toInt()} BPM',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBloodPressureChart(List<dynamic> vitals, bool isDark) {
    final bpData = vitals
        .where((v) => v.systolic != null && v.diastolic != null)
        .toList();

    if (bpData.isEmpty) {
      return Center(
        child: Text(
          'No blood pressure data',
          style: TextStyle(color: AppColors.textTertiary),
        ),
      );
    }

    final systolicSpots = bpData
        .map((v) => FlSpot(
              v.recordedAt.millisecondsSinceEpoch.toDouble(),
              v.systolic!.toDouble(),
            ))
        .toList();

    final diastolicSpots = bpData
        .map((v) => FlSpot(
              v.recordedAt.millisecondsSinceEpoch.toDouble(),
              v.diastolic!.toDouble(),
            ))
        .toList();

    systolicSpots.sort((a, b) => a.x.compareTo(b.x));
    diastolicSpots.sort((a, b) => a.x.compareTo(b.x));

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 20,
          getDrawingHorizontalLine: (value) => FlLine(
            color: isDark
                ? AppColors.borderDark.withValues(alpha: 0.5)
                : AppColors.border.withValues(alpha: 0.5),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: 20,
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 11,
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              interval: 86400000,
              getTitlesWidget: (value, meta) {
                final date = DateTime.fromMillisecondsSinceEpoch(value.toInt());
                return Text(
                  DateFormat('E').format(date),
                  style: TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 11,
                  ),
                );
              },
            ),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          // Systolic line
          LineChartBarData(
            spots: systolicSpots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: AppColors.bloodPressure,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) =>
                  FlDotCirclePainter(
                radius: 4,
                color: AppColors.bloodPressure,
                strokeWidth: 2,
                strokeColor: Colors.white,
              ),
            ),
          ),
          // Diastolic line
          LineChartBarData(
            spots: diastolicSpots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: AppColors.bloodPressure.withValues(alpha: 0.5),
            barWidth: 2,
            isStrokeCapRound: true,
            dashArray: [5, 3],
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) =>
                  FlDotCirclePainter(
                radius: 3,
                color: AppColors.bloodPressure.withValues(alpha: 0.7),
                strokeWidth: 2,
                strokeColor: Colors.white,
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.secondary,
            tooltipRoundedRadius: 8,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final isSystolic = spot.barIndex == 0;
                return LineTooltipItem(
                  '${isSystolic ? 'SYS' : 'DIA'}: ${spot.y.toInt()}',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }
}

class _MetricTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _MetricTab({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? color : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

