import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../auth/providers/auth_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _medicationReminders = true;
  bool _appointmentReminders = true;
  bool _vitalAlerts = true;
  bool _biometricLogin = false;
  bool _darkMode = false;

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Sign Out',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authNotifierProvider.notifier).signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settings),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: AppSpacing.paddingScreen,
        children: [
          // Notifications Section
          _SettingsSection(
            title: AppStrings.notifications,
            children: [
              _SettingsSwitch(
                icon: Icons.medication_rounded,
                title: AppStrings.medicationReminders,
                subtitle: 'Get reminded when to take your medications',
                value: _medicationReminders,
                onChanged: (value) =>
                    setState(() => _medicationReminders = value),
              ),
              _SettingsSwitch(
                icon: Icons.calendar_today_rounded,
                title: AppStrings.appointmentReminders,
                subtitle: 'Receive reminders for upcoming appointments',
                value: _appointmentReminders,
                onChanged: (value) =>
                    setState(() => _appointmentReminders = value),
              ),
              _SettingsSwitch(
                icon: Icons.favorite_rounded,
                title: AppStrings.vitalAlerts,
                subtitle: 'Alert when vitals are outside normal range',
                value: _vitalAlerts,
                onChanged: (value) => setState(() => _vitalAlerts = value),
                showDivider: false,
              ),
            ],
          ).animate().fadeIn().slideX(begin: -0.05),

          const SizedBox(height: 16),

          // Privacy & Security
          _SettingsSection(
            title: AppStrings.privacy,
            children: [
              _SettingsSwitch(
                icon: Icons.fingerprint_rounded,
                title: AppStrings.biometricLogin,
                subtitle: 'Use fingerprint or Face ID to login',
                value: _biometricLogin,
                onChanged: (value) => setState(() => _biometricLogin = value),
              ),
              _SettingsTile(
                icon: Icons.backup_rounded,
                title: AppStrings.dataBackup,
                subtitle: 'Backup your health data',
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.download_rounded,
                title: AppStrings.exportData,
                subtitle: 'Export data as PDF report',
                onTap: () {},
                showDivider: false,
              ),
            ],
          ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.05),

          const SizedBox(height: 16),

          // Appearance
          _SettingsSection(
            title: AppStrings.appearance,
            children: [
              _SettingsSwitch(
                icon: Icons.dark_mode_rounded,
                title: AppStrings.darkMode,
                subtitle: 'Switch to dark theme',
                value: _darkMode,
                onChanged: (value) => setState(() => _darkMode = value),
              ),
              _SettingsTile(
                icon: Icons.language_rounded,
                title: AppStrings.language,
                subtitle: 'English',
                onTap: () {},
                showDivider: false,
              ),
            ],
          ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.05),

          const SizedBox(height: 16),

          // About
          _SettingsSection(
            title: AppStrings.about,
            children: [
              _SettingsTile(
                icon: Icons.info_outline_rounded,
                title: AppStrings.version,
                subtitle: '1.0.0',
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.description_outlined,
                title: AppStrings.termsOfService,
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.privacy_tip_outlined,
                title: AppStrings.privacyPolicy,
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.help_outline_rounded,
                title: AppStrings.support,
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.star_outline_rounded,
                title: AppStrings.rateApp,
                onTap: () {},
                showDivider: false,
              ),
            ],
          ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.05),

          const SizedBox(height: 24),

          // Sign Out Button
          Container(
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.cardBackgroundDark
                  : AppColors.cardBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.error.withValues(alpha: 0.3),
              ),
            ),
            child: ListTile(
              onTap: _signOut,
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.error,
                  size: 20,
                ),
              ),
              title: const Text(
                AppStrings.signOut,
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.error,
              ),
            ),
          ).animate().fadeIn(delay: 400.ms),

          const SizedBox(height: 32),

          // App info
          Center(
            child: Column(
              children: [
                Text(
                  AppStrings.appName,
                  style: TextStyle(
                    color: AppColors.textTertiary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Made with ❤️ for your health',
                  style: TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 500.ms),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.cardBackgroundDark
                : AppColors.cardBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.border,
            ),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool showDivider;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          subtitle: subtitle != null
              ? Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                )
              : null,
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textTertiary,
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: 64,
            color: isDark ? AppColors.borderDark : AppColors.border,
          ),
      ],
    );
  }
}

class _SettingsSwitch extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool showDivider;

  const _SettingsSwitch({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        SwitchListTile(
          value: value,
          onChanged: onChanged,
          secondary: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          subtitle: subtitle != null
              ? Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                )
              : null,
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: 64,
            color: isDark ? AppColors.borderDark : AppColors.border,
          ),
      ],
    );
  }
}

