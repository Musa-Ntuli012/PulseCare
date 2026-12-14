import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../router/app_router.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/user_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final userProfile = ref.watch(userProfileProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF5F5),
              AppColors.background,
            ],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // Header with profile info
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Profile header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppStrings.profile,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            onPressed: () => context.push(AppRoutes.settings),
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.surfaceVariantDark
                                    : AppColors.backgroundSecondary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.settings_rounded,
                                color: isDark
                                    ? AppColors.textSecondaryDark
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ).animate().fadeIn().slideX(begin: -0.1),

                      const SizedBox(height: 24),

                      // Avatar and name
                      Column(
                        children: [
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 50,
                                backgroundColor:
                                    AppColors.primary.withValues(alpha: 0.1),
                                backgroundImage: user?.photoURL != null
                                    ? NetworkImage(user!.photoURL!)
                                    : null,
                                child: user?.photoURL == null
                                    ? Text(
                                        (userProfile?.fullName ??
                                                user?.displayName ??
                                                'U')[0]
                                            .toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 36,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primary,
                                        ),
                                      )
                                    : null,
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: () => context.push('/profile/edit'),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.edit_rounded,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            userProfile?.fullName ??
                                user?.displayName ??
                                'User',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user?.email ?? '',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 200.ms).scale(
                            begin: const Offset(0.9, 0.9),
                          ),
                    ],
                  ),
                ),
              ),

              // Quick stats
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Blood Type',
                          value: userProfile?.bloodType ?? '--',
                          icon: Icons.bloodtype_rounded,
                          color: AppColors.error,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          label: 'Age',
                          value: userProfile?.age?.toString() ?? '--',
                          icon: Icons.cake_rounded,
                          color: AppColors.secondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          label: 'Contacts',
                          value:
                              '${userProfile?.emergencyContacts.length ?? 0}',
                          icon: Icons.people_rounded,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 300.ms),
                ),
              ),

              // Profile sections
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Personal Information
                      _ProfileSection(
                        title: AppStrings.personalInfo,
                        icon: Icons.person_rounded,
                        children: [
                          _ProfileTile(
                            label: AppStrings.fullName,
                            value: userProfile?.fullName ??
                                user?.displayName ??
                                'Not set',
                          ),
                          _ProfileTile(
                            label: AppStrings.dateOfBirth,
                            value: userProfile?.dateOfBirth != null
                                ? DateFormat('MMM d, yyyy')
                                    .format(userProfile!.dateOfBirth!)
                                : 'Not set',
                          ),
                          _ProfileTile(
                            label: AppStrings.gender,
                            value: userProfile?.gender ?? 'Not set',
                          ),
                          _ProfileTile(
                            label: AppStrings.phoneNumber,
                            value: userProfile?.phoneNumber ?? 'Not set',
                            showDivider: false,
                          ),
                        ],
                      ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.05),

                      const SizedBox(height: 16),

                      // Medical Information
                      _ProfileSection(
                        title: AppStrings.medicalHistory,
                        icon: Icons.medical_information_rounded,
                        children: [
                          _ProfileTile(
                            label: AppStrings.bloodType,
                            value: userProfile?.bloodType ?? 'Not set',
                          ),
                          _ProfileTile(
                            label: AppStrings.pacemakerModel,
                            value: userProfile?.pacemakerModel ?? 'Not set',
                          ),
                          _ProfileTile(
                            label: AppStrings.implantDate,
                            value: userProfile?.implantDate != null
                                ? DateFormat('MMM d, yyyy')
                                    .format(userProfile!.implantDate!)
                                : 'Not set',
                          ),
                          _ProfileTile(
                            label: AppStrings.allergies,
                            value: userProfile?.allergies.isNotEmpty == true
                                ? userProfile!.allergies.join(', ')
                                : 'None',
                            showDivider: false,
                          ),
                        ],
                      ).animate().fadeIn(delay: 500.ms).slideX(begin: 0.05),

                      const SizedBox(height: 16),

                      // Health Insurance
                      _ProfileSection(
                        title: AppStrings.healthInsurance,
                        icon: Icons.verified_user_rounded,
                        children: [
                          _ProfileTile(
                            label: AppStrings.provider,
                            value: userProfile?.healthInsurance?.provider ??
                                'Not set',
                          ),
                          _ProfileTile(
                            label: AppStrings.policyNumber,
                            value: userProfile?.healthInsurance?.policyNumber ??
                                'Not set',
                            showDivider: false,
                          ),
                        ],
                      ).animate().fadeIn(delay: 600.ms).slideX(begin: 0.05),

                      const SizedBox(height: 16),

                      // Emergency Contacts
                      _ProfileSection(
                        title: AppStrings.emergencyContacts,
                        icon: Icons.emergency_rounded,
                        action: TextButton.icon(
                          onPressed: () {
                            // Add emergency contact
                          },
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Add'),
                        ),
                        children: userProfile?.emergencyContacts.isEmpty == true
                            ? [
                                const _ProfileTile(
                                  label: 'No emergency contacts',
                                  value: 'Add contacts for safety',
                                  showDivider: false,
                                ),
                              ]
                            : userProfile?.emergencyContacts
                                    .asMap()
                                    .entries
                                    .map((entry) => _ProfileTile(
                                          label: entry.value.relationship,
                                          value:
                                              '${entry.value.name}\n${entry.value.phoneNumber}',
                                          showDivider: entry.key <
                                              userProfile.emergencyContacts
                                                      .length -
                                                  1,
                                        ))
                                    .toList() ??
                                [],
                      ).animate().fadeIn(delay: 700.ms).slideX(begin: 0.05),

                      const SizedBox(height: 24),

                      // Edit Profile Button
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => context.push('/profile/edit'),
                          icon: const Icon(Icons.edit_rounded),
                          label: const Text(AppStrings.editProfile),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ).animate().fadeIn(delay: 800.ms),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardBackgroundDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  final Widget? action;

  const _ProfileSection({
    required this.title,
    required this.icon,
    required this.children,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardBackgroundDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (action != null) action!,
              ],
            ),
          ),
          Divider(height: 1, color: isDark ? AppColors.borderDark : AppColors.border),
          ...children,
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final String label;
  final String value;
  final bool showDivider;

  const _ProfileTile({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  label,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: isDark ? AppColors.borderDark : AppColors.border,
          ),
      ],
    );
  }
}

