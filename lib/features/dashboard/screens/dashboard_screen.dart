import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../router/app_router.dart';
import '../../auth/providers/auth_provider.dart';
import '../../medications/providers/medications_provider.dart';
import '../../profile/providers/user_provider.dart';
import '../providers/vitals_provider.dart';
import '../widgets/vital_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/vitals_chart.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return AppStrings.goodMorning;
    if (hour < 17) return AppStrings.goodAfternoon;
    return AppStrings.goodEvening;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final userProfile = ref.watch(userProfileProvider);
    final latestVital = ref.watch(latestVitalProvider);
    final vitalsAsync = ref.watch(vitalsStreamProvider);
    final upcomingDoses = ref.watch(upcomingDosesProvider);

    final displayName = userProfile?.firstName ?? user?.displayName?.split(' ').first ?? 'there';

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF5F5),
              AppColors.background,
              AppColors.backgroundSecondary,
            ],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getGreeting(),
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            displayName,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              // TODO: Notifications
                            },
                            icon: const Icon(Icons.notifications_outlined),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => context.push(AppRoutes.profile),
                            child: CircleAvatar(
                              radius: 22,
                              backgroundColor: AppColors.primary.withOpacity(0.1),
                              backgroundImage: user?.photoURL != null
                                  ? NetworkImage(user!.photoURL!)
                                  : null,
                              child: user?.photoURL == null
                                  ? Text(
                                      displayName[0].toUpperCase(),
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Today's Overview Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppStrings.todayOverview,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      TextButton(
                        onPressed: () =>
                            context.push('/vitals-history'),
                        child: const Text(AppStrings.viewAll),
                      ),
                    ],
                  ),
                ),
              ),

              // Vital Cards Grid
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: vitalsAsync.when(
                  loading: () => const SliverToBoxAdapter(
                    child: VitalsShimmerGrid(),
                  ),
                  error: (e, _) => SliverToBoxAdapter(
                    child: Center(
                      child: Text('Error loading vitals: $e'),
                    ),
                  ),
                  data: (_) => SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.1,
                    ),
                    delegate: SliverChildListDelegate([
                      // Heart Rate Card
                      VitalCard(
                        title: AppStrings.heartRate,
                        value: latestVital?.heartRate?.toString() ?? '--',
                        unit: AppStrings.bpm,
                        icon: Icons.favorite_rounded,
                        color: AppColors.heartRate,
                        status: latestVital?.heartRateStatus,
                        trend: 'stable',
                      ),

                      // Blood Pressure Card
                      VitalCard(
                        title: AppStrings.bloodPressure,
                        value: latestVital?.bloodPressureDisplay ?? '--/--',
                        unit: AppStrings.mmHg,
                        icon: Icons.speed_rounded,
                        color: AppColors.bloodPressure,
                        status: latestVital?.bloodPressureStatus,
                        trend: 'stable',
                      ),

                      // Pulse Strength Card
                      VitalCard(
                        title: AppStrings.pulseStrength,
                        value: latestVital?.pulseStrength?.name.toUpperCase() ?? '--',
                        unit: '',
                        icon: Icons.waves_rounded,
                        color: AppColors.pulseStrength,
                        showTrend: false,
                      ),

                      // Fatigue Level Card
                      VitalCard(
                        title: AppStrings.fatigueLevel,
                        value: latestVital?.fatigueLevel?.toString() ?? '--',
                        unit: '/10',
                        icon: Icons.battery_charging_full_rounded,
                        color: AppColors.fatigue,
                        emoji: latestVital?.fatigueEmoji,
                        showTrend: false,
                      ),
                    ]),
                  ),
                ),
              ),

              // Chart Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.weeklyTrend,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 16),
                      const VitalsChart(),
                    ],
                  ),
                ),
              ),

              // Quick Actions
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Text(
                    AppStrings.quickActions,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: QuickActionCard(
                          icon: Icons.add_circle_outline_rounded,
                          title: AppStrings.addVitals,
                          color: AppColors.primary,
                          onTap: () => context.push('/add-vitals'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: QuickActionCard(
                          icon: Icons.medication_outlined,
                          title: AppStrings.medications,
                          color: AppColors.secondary,
                          onTap: () => context.go(AppRoutes.medications),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: QuickActionCard(
                          icon: Icons.sos_rounded,
                          title: AppStrings.sos,
                          color: AppColors.error,
                          onTap: () => context.go(AppRoutes.emergency),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Upcoming Medications
              if (upcomingDoses.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppStrings.upcomingDoses,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        TextButton(
                          onPressed: () => context.go(AppRoutes.medications),
                          child: const Text(AppStrings.viewAll),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final dose = upcomingDoses[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: PremiumCard(
                            onTap: () => context.go(AppRoutes.medications),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.medication_rounded,
                                    color: AppColors.secondary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        dose.medication.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        dose.medication.dosage,
                                        style: TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      dose.formattedTime,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.secondary,
                                      ),
                                    ),
                                    if (dose.isNext)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.success.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'Next',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.success,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: upcomingDoses.length.clamp(0, 3),
                    ),
                  ),
                ),
              ],

              // Last recorded
              if (latestVital != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    child: Text(
                      'Last recorded: ${DateFormat('MMM d, h:mm a').format(latestVital.recordedAt)}',
                      style: TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),

              // Bottom padding
              const SliverToBoxAdapter(
                child: SizedBox(height: 100),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/add-vitals'),
        icon: const Icon(Icons.add_rounded),
        label: const Text(AppStrings.addVitals),
      ),
    );
  }
}

