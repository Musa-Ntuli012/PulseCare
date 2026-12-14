import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../models/vital_model.dart';
import '../providers/vitals_provider.dart';

class VitalsHistoryScreen extends ConsumerWidget {
  const VitalsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vitalsAsync = ref.watch(vitalsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vitals History'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: vitalsAsync.when(
        loading: () => const Padding(
          padding: AppSpacing.paddingScreen,
          child: MedicationShimmerList(itemCount: 5),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (vitals) {
          if (vitals.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 64,
                    color: AppColors.textTertiary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No vitals recorded yet',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Start tracking your health by adding vitals',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textTertiary,
                        ),
                  ),
                ],
              ),
            );
          }

          // Group vitals by date
          final groupedVitals = <String, List<VitalModel>>{};
          for (final vital in vitals) {
            final dateKey = DateFormat('yyyy-MM-dd').format(vital.recordedAt);
            groupedVitals.putIfAbsent(dateKey, () => []).add(vital);
          }

          return ListView.builder(
            padding: AppSpacing.paddingScreen,
            itemCount: groupedVitals.length,
            itemBuilder: (context, index) {
              final dateKey = groupedVitals.keys.elementAt(index);
              final dayVitals = groupedVitals[dateKey]!;
              final date = DateTime.parse(dateKey);

              String dateLabel;
              final now = DateTime.now();
              final yesterday = now.subtract(const Duration(days: 1));

              if (date.year == now.year &&
                  date.month == now.month &&
                  date.day == now.day) {
                dateLabel = 'Today';
              } else if (date.year == yesterday.year &&
                  date.month == yesterday.month &&
                  date.day == yesterday.day) {
                dateLabel = 'Yesterday';
              } else {
                dateLabel = DateFormat('EEEE, MMM d').format(date);
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      dateLabel,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  ...dayVitals.asMap().entries.map((entry) {
                    final i = entry.key;
                    final vital = entry.value;
                    return _VitalHistoryCard(vital: vital)
                        .animate()
                        .fadeIn(delay: Duration(milliseconds: 50 * i))
                        .slideX(begin: 0.05);
                  }),
                  const SizedBox(height: 8),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _VitalHistoryCard extends StatelessWidget {
  final VitalModel vital;

  const _VitalHistoryCard({required this.vital});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardBackgroundDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Time and status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.access_time_rounded,
                    size: 16,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    DateFormat('h:mm a').format(vital.recordedAt),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              if (_hasAbnormalReadings())
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.warning_rounded,
                        size: 14,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Review',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Vitals grid
          Row(
            children: [
              if (vital.heartRate != null)
                Expanded(
                  child: _VitalItem(
                    icon: Icons.favorite_rounded,
                    color: AppColors.heartRate,
                    value: '${vital.heartRate}',
                    unit: 'BPM',
                    label: 'Heart Rate',
                  ),
                ),
              if (vital.systolic != null && vital.diastolic != null)
                Expanded(
                  child: _VitalItem(
                    icon: Icons.speed_rounded,
                    color: AppColors.bloodPressure,
                    value: vital.bloodPressureDisplay,
                    unit: 'mmHg',
                    label: 'Blood Pressure',
                  ),
                ),
            ],
          ),

          if (vital.pulseStrength != null || vital.fatigueLevel != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (vital.pulseStrength != null)
                  Expanded(
                    child: _VitalItem(
                      icon: Icons.waves_rounded,
                      color: AppColors.pulseStrength,
                      value: vital.pulseStrength!.name[0].toUpperCase() +
                          vital.pulseStrength!.name.substring(1),
                      unit: '',
                      label: 'Pulse Strength',
                    ),
                  ),
                if (vital.fatigueLevel != null)
                  Expanded(
                    child: _VitalItem(
                      icon: Icons.battery_charging_full_rounded,
                      color: AppColors.fatigue,
                      value: '${vital.fatigueLevel}/10',
                      unit: vital.fatigueEmoji,
                      label: 'Fatigue',
                    ),
                  ),
              ],
            ),
          ],

          if (vital.notes != null && vital.notes!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.surfaceVariantDark
                    : AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.notes_rounded,
                    size: 16,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      vital.notes!,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  bool _hasAbnormalReadings() {
    return vital.heartRateStatus == HeartRateStatus.high ||
        vital.heartRateStatus == HeartRateStatus.low ||
        vital.bloodPressureStatus == BloodPressureStatus.high ||
        vital.bloodPressureStatus == BloodPressureStatus.low;
  }
}

class _VitalItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String unit;
  final String label;

  const _VitalItem({
    required this.icon,
    required this.color,
    required this.value,
    required this.unit,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (unit.isNotEmpty) ...[
                  const SizedBox(width: 2),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 1),
                    child: Text(
                      unit,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

