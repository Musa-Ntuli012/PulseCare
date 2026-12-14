import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/animated_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/user_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _pacemakerController = TextEditingController();
  
  String? _selectedBloodType;
  String? _selectedGender;
  DateTime? _dateOfBirth;
  DateTime? _implantDate;
  bool _isLoading = false;
  bool _initialized = false;

  final List<String> _bloodTypes = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];
  final List<String> _genders = ['Male', 'Female', 'Other', 'Prefer not to say'];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _pacemakerController.dispose();
    super.dispose();
  }

  void _initializeData(UserModel? userProfile) {
    if (_initialized || userProfile == null) return;
    
    _nameController.text = userProfile.fullName;
    _phoneController.text = userProfile.phoneNumber ?? '';
    _pacemakerController.text = userProfile.pacemakerModel ?? '';
    _selectedBloodType = userProfile.bloodType;
    _selectedGender = userProfile.gender;
    _dateOfBirth = userProfile.dateOfBirth;
    _implantDate = userProfile.implantDate;
    
    _initialized = true;
  }

  Future<void> _selectDateOfBirth() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(1990),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() => _dateOfBirth = date);
    }
  }

  Future<void> _selectImplantDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _implantDate ?? DateTime.now(),
      firstDate: DateTime(1980),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() => _implantDate = date);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final user = ref.read(currentUserProvider);
      final existingProfile = ref.read(userProfileProvider);
      
      if (user == null) throw 'User not authenticated';
      
      final updatedProfile = (existingProfile ?? UserModel(
        id: user.uid,
        email: user.email ?? '',
        fullName: _nameController.text,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      )).copyWith(
        fullName: _nameController.text,
        phoneNumber: _phoneController.text.isNotEmpty ? _phoneController.text : null,
        gender: _selectedGender,
        bloodType: _selectedBloodType,
        dateOfBirth: _dateOfBirth,
        pacemakerModel: _pacemakerController.text.isNotEmpty ? _pacemakerController.text : null,
        implantDate: _implantDate,
        updatedAt: DateTime.now(),
      );
      
      // Check if profile exists to decide create vs update
      if (existingProfile == null) {
        await ref.read(userProfileNotifierProvider.notifier).createProfile(updatedProfile);
      } else {
        await ref.read(userProfileNotifierProvider.notifier).updateProfile(updatedProfile);
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Profile updated successfully'),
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
            behavior: SnackBarBehavior.floating,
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
    final userProfile = ref.watch(userProfileProvider);
    final user = ref.watch(currentUserProvider);
    
    // Initialize data from existing profile
    _initializeData(userProfile);
    
    // If no profile, initialize from auth user
    if (!_initialized && user != null) {
      _nameController.text = user.displayName ?? '';
      _initialized = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.editProfile),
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
            // Full Name
            CustomTextField(
              label: AppStrings.fullName,
              hint: 'Enter your full name',
              controller: _nameController,
              prefixIcon: Icons.person_outlined,
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return AppStrings.fieldRequired;
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            // Phone Number
            CustomTextField(
              label: AppStrings.phoneNumber,
              hint: 'Enter your phone number',
              controller: _phoneController,
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),

            const SizedBox(height: 20),

            // Date of Birth
            Text(
              AppStrings.dateOfBirth,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _selectDateOfBirth,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceVariantDark
                      : AppColors.backgroundSecondary,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? AppColors.borderDark : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _dateOfBirth != null
                          ? DateFormat('MMM d, yyyy').format(_dateOfBirth!)
                          : 'Select date of birth',
                      style: TextStyle(
                        color: _dateOfBirth != null
                            ? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimary)
                            : AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Gender
            Text(
              AppStrings.gender,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.surfaceVariantDark
                    : AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.border,
                ),
              ),
              child: DropdownButtonFormField<String>(
                value: _selectedGender,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                ),
                hint: const Text('Select gender'),
                items: _genders.map((gender) {
                  return DropdownMenuItem(
                    value: gender,
                    child: Text(gender),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedGender = value);
                },
              ),
            ),

            const SizedBox(height: 20),

            // Blood Type
            Text(
              AppStrings.bloodType,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _bloodTypes.map((type) {
                final isSelected = _selectedBloodType == type;
                return GestureDetector(
                  onTap: () => setState(() => _selectedBloodType = type),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withOpacity(0.15)
                          : (isDark
                              ? AppColors.surfaceVariantDark
                              : AppColors.backgroundSecondary),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : (isDark ? AppColors.borderDark : AppColors.border),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Text(
                      type,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected
                            ? AppColors.primary
                            : (isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimary),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),
            
            // Medical Information Section
            Text(
              'Medical Information',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            
            const SizedBox(height: 16),

            // Pacemaker Model
            CustomTextField(
              label: AppStrings.pacemakerModel,
              hint: 'Enter pacemaker model',
              controller: _pacemakerController,
              prefixIcon: Icons.medical_services_outlined,
              textCapitalization: TextCapitalization.words,
            ),

            const SizedBox(height: 20),

            // Implant Date
            Text(
              AppStrings.implantDate,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _selectImplantDate,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceVariantDark
                      : AppColors.backgroundSecondary,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? AppColors.borderDark : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _implantDate != null
                          ? DateFormat('MMM d, yyyy').format(_implantDate!)
                          : 'Select implant date',
                      style: TextStyle(
                        color: _implantDate != null
                            ? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimary)
                            : AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Save Button
            PrimaryButton(
              text: AppStrings.save,
              onPressed: _saveProfile,
              isLoading: _isLoading,
              icon: Icons.check_rounded,
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
