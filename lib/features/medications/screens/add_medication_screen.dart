import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/animated_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../models/medication_model.dart';
import '../providers/medications_provider.dart';

class AddMedicationScreen extends ConsumerStatefulWidget {
  const AddMedicationScreen({super.key});

  @override
  ConsumerState<AddMedicationScreen> createState() =>
      _AddMedicationScreenState();
}

class _AddMedicationScreenState extends ConsumerState<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _notesController = TextEditingController();

  MedicationFrequency _frequency = MedicationFrequency.onceDaily;
  List<TimeOfDay> _reminderTimes = [const TimeOfDay(hour: 8, minute: 0)];
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectTime(int index) async {
    final time = await showTimePicker(
      context: context,
      initialTime: _reminderTimes[index],
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (time != null) {
      setState(() {
        _reminderTimes[index] = time;
      });
    }
  }

  void _addReminderTime() {
    if (_reminderTimes.length < 4) {
      setState(() {
        _reminderTimes.add(const TimeOfDay(hour: 12, minute: 0));
      });
    }
  }

  void _removeReminderTime(int index) {
    if (_reminderTimes.length > 1) {
      setState(() {
        _reminderTimes.removeAt(index);
      });
    }
  }

  Future<void> _saveMedication() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final medication = MedicationModel(
        id: const Uuid().v4(),
        userId: '',
        name: _nameController.text,
        dosage: _dosageController.text,
        frequency: _frequency,
        reminderTimes: _reminderTimes,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        startDate: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await ref.read(medicationsNotifierProvider.notifier).addMedication(medication);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(AppStrings.medicationAdded),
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
        title: const Text(AppStrings.addMedication),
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
            // Medication Name
            CustomTextField(
              label: AppStrings.medicationName,
              hint: 'e.g., Aspirin, Metoprolol',
              controller: _nameController,
              prefixIcon: Icons.medication_outlined,
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return AppStrings.fieldRequired;
                }
                return null;
              },
            ).animate().fadeIn().slideX(begin: -0.1),

            const SizedBox(height: 20),

            // Dosage
            CustomTextField(
              label: AppStrings.dosage,
              hint: 'e.g., 50mg, 1 tablet',
              controller: _dosageController,
              prefixIcon: Icons.science_outlined,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return AppStrings.fieldRequired;
                }
                return null;
              },
            ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.1),

            const SizedBox(height: 20),

            // Frequency
            Text(
              AppStrings.frequency,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
              ),
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.surfaceVariantDark
                    : AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonFormField<MedicationFrequency>(
                initialValue: _frequency,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12),
                ),
                items: MedicationFrequency.values.map((freq) {
                  return DropdownMenuItem(
                    value: freq,
                    child: Text(freq.displayName),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _frequency = value);
                    // Adjust reminder times based on frequency
                    _adjustReminderTimes(value);
                  }
                },
              ),
            ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.1),

            const SizedBox(height: 24),

            // Reminder Times
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Reminder Times',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondary,
                  ),
                ),
                if (_reminderTimes.length < 4)
                  TextButton.icon(
                    onPressed: _addReminderTime,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add'),
                  ),
              ],
            ).animate().fadeIn(delay: 300.ms),

            const SizedBox(height: 8),

            ...List.generate(_reminderTimes.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _selectTime(index),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.surfaceVariantDark
                                : AppColors.backgroundSecondary,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.borderDark
                                  : AppColors.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.access_time_rounded,
                                color: AppColors.secondary,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '${_reminderTimes[index].hour.toString().padLeft(2, '0')}:${_reminderTimes[index].minute.toString().padLeft(2, '0')}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _reminderTimes[index].period == DayPeriod.am
                                    ? 'AM'
                                    : 'PM',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (_reminderTimes.length > 1)
                      IconButton(
                        onPressed: () => _removeReminderTime(index),
                        icon: const Icon(
                          Icons.remove_circle_outline_rounded,
                          color: AppColors.error,
                        ),
                      ),
                  ],
                ),
              ).animate().fadeIn(delay: Duration(milliseconds: 350 + index * 50));
            }),

            const SizedBox(height: 20),

            // Notes
            CustomTextField(
              label: AppStrings.notes,
              hint: 'Add any notes about this medication...',
              controller: _notesController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.1),

            const SizedBox(height: 32),

            // Save Button
            PrimaryButton(
              text: AppStrings.save,
              onPressed: _saveMedication,
              isLoading: _isLoading,
              icon: Icons.check_rounded,
              gradientColors: AppColors.secondaryGradient,
            ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _adjustReminderTimes(MedicationFrequency frequency) {
    switch (frequency) {
      case MedicationFrequency.onceDaily:
        _reminderTimes = [const TimeOfDay(hour: 8, minute: 0)];
        break;
      case MedicationFrequency.twiceDaily:
        _reminderTimes = [
          const TimeOfDay(hour: 8, minute: 0),
          const TimeOfDay(hour: 20, minute: 0),
        ];
        break;
      case MedicationFrequency.threeTimesDaily:
        _reminderTimes = [
          const TimeOfDay(hour: 8, minute: 0),
          const TimeOfDay(hour: 14, minute: 0),
          const TimeOfDay(hour: 20, minute: 0),
        ];
        break;
      case MedicationFrequency.fourTimesDaily:
        _reminderTimes = [
          const TimeOfDay(hour: 8, minute: 0),
          const TimeOfDay(hour: 12, minute: 0),
          const TimeOfDay(hour: 16, minute: 0),
          const TimeOfDay(hour: 20, minute: 0),
        ];
        break;
      default:
        _reminderTimes = [const TimeOfDay(hour: 8, minute: 0)];
    }
    setState(() {});
  }
}

