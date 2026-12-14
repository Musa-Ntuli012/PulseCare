import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/user_model.dart';
import '../../profile/providers/user_provider.dart';
import '../widgets/add_contact_dialog.dart';

class EmergencyScreen extends ConsumerStatefulWidget {
  const EmergencyScreen({super.key});

  @override
  ConsumerState<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends ConsumerState<EmergencyScreen>
    with SingleTickerProviderStateMixin {
  bool _isSOSActive = false;
  int _countdown = 3;
  Timer? _countdownTimer;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _startSOS() {
    HapticFeedback.heavyImpact();
    setState(() {
      _isSOSActive = true;
      _countdown = 3;
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 1) {
        HapticFeedback.mediumImpact();
        setState(() => _countdown--);
      } else {
        timer.cancel();
        _sendEmergencyAlert();
      }
    });
  }

  void _cancelSOS() {
    _countdownTimer?.cancel();
    setState(() {
      _isSOSActive = false;
      _countdown = 3;
    });
  }

  Future<void> _sendEmergencyAlert() async {
    HapticFeedback.heavyImpact();
    
    // Get location
    String locationInfo = '';
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.always || 
          permission == LocationPermission.whileInUse) {
        final position = await Geolocator.getCurrentPosition();
        locationInfo = 'https://maps.google.com/?q=${position.latitude},${position.longitude}';
      }
    } catch (e) {
      debugPrint('Location error: $e');
    }

    // Send SMS to emergency contacts
    final userProfile = ref.read(userProfileProvider);
    final contacts = userProfile?.emergencyContacts ?? [];
    
    for (final contact in contacts) {
      final message = 'EMERGENCY: I need help! ${locationInfo.isNotEmpty ? "My location: $locationInfo" : ""}';
      final uri = Uri.parse('sms:${contact.phoneNumber}?body=${Uri.encodeComponent(message)}');
      try {
        await launchUrl(uri);
      } catch (e) {
        debugPrint('SMS error: $e');
      }
    }
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white),
              SizedBox(width: 12),
              Text(AppStrings.alertSent),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
      
      setState(() {
        _isSOSActive = false;
        _countdown = 3;
      });
    }
  }

  Future<void> _callEmergency() async {
    final uri = Uri.parse('tel:911');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _shareLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      
      if (permission == LocationPermission.denied || 
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permission denied')),
          );
        }
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      final locationUrl = 'https://maps.google.com/?q=${position.latitude},${position.longitude}';
      
      await Share.share(
        'My current location: $locationUrl',
        subject: 'My Location',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error getting location: $e')),
        );
      }
    }
  }

  void _showAddContactDialog([EmergencyContact? existingContact, int? index]) {
    showDialog(
      context: context,
      builder: (context) => AddContactDialog(
        existingContact: existingContact,
        editIndex: index,
      ),
    );
  }

  Future<void> _deleteContact(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Contact'),
        content: const Text('Are you sure you want to remove this emergency contact?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final userProfile = ref.read(userProfileProvider);
      if (userProfile != null) {
        final updatedContacts = [...userProfile.emergencyContacts];
        updatedContacts.removeAt(index);
        
        await ref.read(userProfileNotifierProvider.notifier).updateProfile(
          userProfile.copyWith(emergencyContacts: updatedContacts),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProfile = ref.watch(userProfileProvider);
    final emergencyContacts = userProfile?.emergencyContacts ?? [];
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _isSOSActive
                ? [
                    AppColors.error.withOpacity(0.2),
                    AppColors.error.withOpacity(0.1),
                    AppColors.background,
                  ]
                : [
                    const Color(0xFFFFF0F0),
                    AppColors.background,
                  ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: screenHeight - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
              ),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 100),
                child: Column(
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Row(
                        children: [
                          Text(
                            AppStrings.emergency,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // SOS Button
                    SizedBox(
                      height: 280,
                      child: Center(
                        child: GestureDetector(
                          onLongPress: _isSOSActive ? null : _startSOS,
                          onLongPressEnd: (_) {
                            if (_countdown > 0 && _isSOSActive) {
                              _cancelSOS();
                            }
                          },
                          child: AnimatedBuilder(
                            animation: _pulseController,
                            builder: (context, child) {
                              return Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Outer pulse rings
                                  if (!_isSOSActive) ...[
                                    Container(
                                      width: 220 + (_pulseController.value * 20),
                                      height: 220 + (_pulseController.value * 20),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.error
                                            .withOpacity(0.1 - (_pulseController.value * 0.1)),
                                      ),
                                    ),
                                    Container(
                                      width: 180 + (_pulseController.value * 15),
                                      height: 180 + (_pulseController.value * 15),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.error
                                            .withOpacity(0.15 - (_pulseController.value * 0.1)),
                                      ),
                                    ),
                                  ],
                                  
                                  // Main SOS button
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    width: _isSOSActive ? 180 : 150,
                                    height: _isSOSActive ? 180 : 150,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: AppColors.emergencyGradient,
                                      ),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.error.withOpacity(0.5),
                                          blurRadius: _isSOSActive ? 40 : 30,
                                          offset: const Offset(0, 10),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: _isSOSActive
                                          ? Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  '$_countdown',
                                                  style: const TextStyle(
                                                    fontSize: 64,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                const Text(
                                                  'Release to cancel',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.white70,
                                                  ),
                                                ),
                                              ],
                                            )
                                          : const Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.sos_rounded,
                                                  color: Colors.white,
                                                  size: 44,
                                                ),
                                                SizedBox(height: 4),
                                                Text(
                                                  'SOS',
                                                  style: TextStyle(
                                                    fontSize: 22,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),

                    // Hold instruction
                    Text(
                      AppStrings.holdForSos,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Quick Actions
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: _QuickActionButton(
                              icon: Icons.local_hospital_rounded,
                              label: 'Call 911',
                              color: AppColors.error,
                              onTap: _callEmergency,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _QuickActionButton(
                              icon: Icons.location_on_rounded,
                              label: 'Share Location',
                              color: AppColors.info,
                              onTap: _shareLocation,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Emergency Contacts
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.cardBackgroundDark
                            : AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                AppStrings.emergencyContacts,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => _showAddContactDialog(),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('Add'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (emergencyContacts.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.people_outline_rounded,
                                      size: 36,
                                      color: AppColors.textTertiary.withOpacity(0.5),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'No emergency contacts',
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Add contacts for quick SOS alerts',
                                      style: TextStyle(
                                        color: AppColors.textTertiary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            ...List.generate(
                              emergencyContacts.length,
                              (index) {
                                final contact = emergencyContacts[index];
                                return _EmergencyContactTile(
                                  name: contact.name,
                                  relationship: contact.relationship,
                                  phone: contact.phoneNumber,
                                  onCall: () async {
                                    final uri = Uri.parse('tel:${contact.phoneNumber}');
                                    if (await canLaunchUrl(uri)) {
                                      await launchUrl(uri);
                                    }
                                  },
                                  onEdit: () => _showAddContactDialog(contact, index),
                                  onDelete: () => _deleteContact(index),
                                );
                              },
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Critical Health Info
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.medical_information_rounded,
                              color: AppColors.warning,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Critical Health Info',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  userProfile?.bloodType != null
                                      ? 'Blood Type: ${userProfile!.bloodType}'
                                      : 'Add your medical information',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.textTertiary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmergencyContactTile extends StatelessWidget {
  final String name;
  final String relationship;
  final String phone;
  final VoidCallback onCall;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _EmergencyContactTile({
    required this.name,
    required this.relationship,
    required this.phone,
    required this.onCall,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: onEdit,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    relationship,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: onCall,
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.call_rounded,
                color: AppColors.success,
                size: 18,
              ),
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: Icon(
              Icons.delete_outline_rounded,
              color: AppColors.error.withOpacity(0.7),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
