import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/animated_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../models/vital_model.dart';
import '../providers/vitals_provider.dart';

class AddVitalsScreen extends ConsumerStatefulWidget {
  const AddVitalsScreen({super.key});

  @override
  ConsumerState<AddVitalsScreen> createState() => _AddVitalsScreenState();
}

class _AddVitalsScreenState extends ConsumerState<AddVitalsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _heartRateController = TextEditingController();
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  final _notesController = TextEditingController();
  
  PulseStrength? _selectedPulseStrength;
  int _fatigueLevel = 5;
  bool _isLoading = false;

  @override
  void dispose() {
    _heartRateController.dispose();
    _systolicController.dispose();
    _diastolicController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveVitals() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final vital = VitalModel(
        id: const Uuid().v4(),
        userId: '',
        heartRate: _heartRateController.text.isNotEmpty
            ? int.parse(_heartRateController.text)
            : null,
        systolic: _systolicController.text.isNotEmpty
            ? int.parse(_systolicController.text)
            : null,
        diastolic: _diastolicController.text.isNotEmpty
            ? int.parse(_diastolicController.text)
            : null,
        pulseStrength: _selectedPulseStrength,
        fatigueLevel: _fatigueLevel,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        recordedAt: DateTime.now(),
        createdAt: DateTime.now(),
      );

      await ref.read(vitalsNotifierProvider.notifier).addVital(vital);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(AppStrings.vitalsSaved),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.addVitals),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: AppSpacing.paddingScreen,
          children: [
            // Heart Rate Section
            _SectionCard(
              title: AppStrings.heartRate,
              icon: Icons.favorite_rounded,
              color: AppColors.heartRate,
              child: CustomTextField(
                hint: 'Enter heart rate',
                controller: _heartRateController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                suffix: const Text('BPM'),
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final hr = int.tryParse(value);
                    if (hr == null || hr < 30 || hr > 250) {
                      return 'Enter valid heart rate (30-250)';
                    }
                  }
                  return null;
                },
              ),
            ).animate().fadeIn().slideX(begin: -0.1),

            const SizedBox(height: 16),

            // Blood Pressure Section
            _SectionCard(
              title: AppStrings.bloodPressure,
              icon: Icons.speed_rounded,
              color: AppColors.bloodPressure,
              child: Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      hint: 'Systolic',
                      controller: _systolicController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          final sys = int.tryParse(value);
                          if (sys == null || sys < 60 || sys > 250) {
                            return 'Invalid';
                          }
                        }
                        return null;
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      '/',
                      style: TextStyle(
                        fontSize: 24,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: CustomTextField(
                      hint: 'Diastolic',
                      controller: _diastolicController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          final dia = int.tryParse(value);
                          if (dia == null || dia < 40 || dia > 150) {
                            return 'Invalid';
                          }
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'mmHg',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.1),

            const SizedBox(height: 16),

            // Pulse Strength Section
            _SectionCard(
              title: AppStrings.pulseStrength,
              icon: Icons.waves_rounded,
              color: AppColors.pulseStrength,
              child: Row(
                children: PulseStrength.values.map((strength) {
                  final isSelected = _selectedPulseStrength == strength;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: strength != PulseStrength.strong ? 8 : 0,
                      ),
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          setState(() => _selectedPulseStrength = strength);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.pulseStrength.withValues(alpha: 0.15)
                                : (isDark
                                    ? AppColors.surfaceVariantDark
                                    : AppColors.backgroundSecondary),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.pulseStrength
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Text(
                            strength.name[0].toUpperCase() +
                                strength.name.substring(1),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AppColors.pulseStrength
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.1),

            const SizedBox(height: 16),

            // Fatigue Level Section
            _SectionCard(
              title: AppStrings.fatigueLevel,
              icon: Icons.battery_charging_full_rounded,
              color: AppColors.fatigue,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _getFatigueEmoji(_fatigueLevel),
                        style: const TextStyle(fontSize: 48),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        '$_fatigueLevel/10',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Slider(
                    value: _fatigueLevel.toDouble(),
                    min: 0,
                    max: 10,
                    divisions: 10,
                    activeColor: _getFatigueColor(_fatigueLevel),
                    onChanged: (value) {
                      HapticFeedback.selectionClick();
                      setState(() => _fatigueLevel = value.round());
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Energetic',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                      Text(
                        'Exhausted',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.1),

            const SizedBox(height: 16),

            // Notes Section
            _SectionCard(
              title: AppStrings.notes,
              icon: Icons.notes_rounded,
              color: AppColors.secondary,
              child: CustomTextField(
                hint: 'Add any notes about how you\'re feeling...',
                controller: _notesController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
              ),
            ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.1),

            const SizedBox(height: 32),

            // Save Button
            PrimaryButton(
              text: AppStrings.saveVitals,
              onPressed: _saveVitals,
              isLoading: _isLoading,
              icon: Icons.check_rounded,
            ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  String _getFatigueEmoji(int level) {
    if (level <= 2) return '😊';
    if (level <= 4) return '🙂';
    if (level <= 6) return '😐';
    if (level <= 8) return '😔';
    return '😫';
  }

  Color _getFatigueColor(int level) {
    if (level <= 3) return AppColors.success;
    if (level <= 6) return AppColors.warning;
    return AppColors.error;
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

