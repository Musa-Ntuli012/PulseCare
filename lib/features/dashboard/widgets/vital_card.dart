import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../models/vital_model.dart';

class VitalCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;
  final dynamic status; // HeartRateStatus or BloodPressureStatus
  final String? trend;
  final String? emoji;
  final bool showTrend;
  final VoidCallback? onTap;

  const VitalCard({
    super.key,
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
    this.status,
    this.trend,
    this.emoji,
    this.showTrend = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardBackgroundDark : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.border,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 22,
                  ),
                )
                    .animate(
                      onPlay: (controller) => controller.repeat(reverse: true),
                    )
                    .scale(
                      begin: const Offset(1, 1),
                      end: const Offset(1.05, 1.05),
                      duration: 1500.ms,
                    ),
                if (_getStatusIndicator() != null) _getStatusIndicator()!,
              ],
            ),

            const Spacer(),

            // Value
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (emoji != null) ...[
                  Text(
                    emoji!,
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  value,
                  style: TextStyle(
                    fontSize: value.length > 5 ? 24 : 32,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                    height: 1,
                  ),
                ),
                if (unit.isNotEmpty) ...[
                  const SizedBox(width: 4),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      unit,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 8),

            // Title
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget? _getStatusIndicator() {
    if (!showTrend) return null;

    Color indicatorColor = AppColors.success;
    IconData indicatorIcon = Icons.check_circle_rounded;
    String statusText = 'Normal';

    if (status is HeartRateStatus) {
      switch (status as HeartRateStatus) {
        case HeartRateStatus.low:
          indicatorColor = AppColors.warning;
          indicatorIcon = Icons.arrow_downward_rounded;
          statusText = 'Low';
          break;
        case HeartRateStatus.high:
          indicatorColor = AppColors.error;
          indicatorIcon = Icons.arrow_upward_rounded;
          statusText = 'High';
          break;
        case HeartRateStatus.normal:
          indicatorColor = AppColors.success;
          indicatorIcon = Icons.check_circle_rounded;
          statusText = 'Normal';
          break;
        case HeartRateStatus.unknown:
          return null;
      }
    } else if (status is BloodPressureStatus) {
      switch (status as BloodPressureStatus) {
        case BloodPressureStatus.low:
          indicatorColor = AppColors.warning;
          indicatorIcon = Icons.arrow_downward_rounded;
          statusText = 'Low';
          break;
        case BloodPressureStatus.elevated:
          indicatorColor = AppColors.warning;
          indicatorIcon = Icons.trending_up_rounded;
          statusText = 'Elevated';
          break;
        case BloodPressureStatus.high:
          indicatorColor = AppColors.error;
          indicatorIcon = Icons.arrow_upward_rounded;
          statusText = 'High';
          break;
        case BloodPressureStatus.normal:
          indicatorColor = AppColors.success;
          indicatorIcon = Icons.check_circle_rounded;
          statusText = 'Normal';
          break;
        case BloodPressureStatus.unknown:
          return null;
      }
    } else {
      return null;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: indicatorColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            indicatorIcon,
            size: 14,
            color: indicatorColor,
          ),
          const SizedBox(width: 4),
          Text(
            statusText,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: indicatorColor,
            ),
          ),
        ],
      ),
    );
  }
}

