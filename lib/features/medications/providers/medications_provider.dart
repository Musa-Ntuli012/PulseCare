import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/medication_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/providers/vitals_provider.dart';

/// Stream of user's medications (active only)
final medicationsStreamProvider = StreamProvider<List<MedicationModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);

  final firestore = ref.watch(firestoreProvider);
  // Query without composite index requirement - filter in app
  return firestore
      .collection('users')
      .doc(user.uid)
      .collection('medications')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => MedicationModel.fromFirestore(doc))
          .where((med) => med.isActive) // Filter active medications in app
          .toList());
});

/// All medications including inactive
final allMedicationsProvider = StreamProvider<List<MedicationModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);

  final firestore = ref.watch(firestoreProvider);
  return firestore
      .collection('users')
      .doc(user.uid)
      .collection('medications')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => MedicationModel.fromFirestore(doc))
          .toList());
});

/// Upcoming doses for today
final upcomingDosesProvider = Provider<List<UpcomingDose>>((ref) {
  final medications = ref.watch(medicationsStreamProvider).valueOrNull ?? [];
  final now = TimeOfDay.now();
  final List<UpcomingDose> upcoming = [];

  for (final med in medications) {
    for (final time in med.reminderTimes) {
      // Check if this time is still upcoming today
      if (time.hour > now.hour ||
          (time.hour == now.hour && time.minute > now.minute)) {
        upcoming.add(UpcomingDose(
          medication: med,
          time: time,
          isNext: false,
        ));
      }
    }
  }

  // Sort by time
  upcoming.sort((a, b) {
    final aMinutes = a.time.hour * 60 + a.time.minute;
    final bMinutes = b.time.hour * 60 + b.time.minute;
    return aMinutes.compareTo(bMinutes);
  });

  // Mark the first one as next
  if (upcoming.isNotEmpty) {
    upcoming[0] = UpcomingDose(
      medication: upcoming[0].medication,
      time: upcoming[0].time,
      isNext: true,
    );
  }

  return upcoming;
});

class UpcomingDose {
  final MedicationModel medication;
  final TimeOfDay time;
  final bool isNext;

  const UpcomingDose({
    required this.medication,
    required this.time,
    this.isNext = false,
  });

  String get formattedTime {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}

/// Medication adherence stream provider
final medicationLogsProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);

  final firestore = ref.watch(firestoreProvider);
  final weekAgo = DateTime.now().subtract(const Duration(days: 7));
  
  // Query all logs and filter in app to avoid composite index
  return firestore
      .collection('users')
      .doc(user.uid)
      .collection('medication_logs')
      .orderBy('scheduledTime', descending: true)
      .limit(100) // Limit to recent logs
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => doc.data())
          .where((log) {
            final scheduledTime = (log['scheduledTime'] as Timestamp?)?.toDate();
            return scheduledTime != null && scheduledTime.isAfter(weekAgo);
          })
          .toList());
});

/// Medication adherence percentage (calculated from logs)
final adherenceProvider = Provider<double>((ref) {
  final logs = ref.watch(medicationLogsProvider).valueOrNull ?? [];
  final medications = ref.watch(medicationsStreamProvider).valueOrNull ?? [];
  
  if (medications.isEmpty) return 0.0;
  
  // Calculate expected doses in the last week
  int expectedDoses = 0;
  for (final med in medications) {
    // Each reminder time is a dose per day for 7 days
    expectedDoses += med.reminderTimes.length * 7;
  }
  
  if (expectedDoses == 0) return 0.0;
  
  // Count taken doses
  final takenDoses = logs.where((log) => log['wasTaken'] == true).length;
  
  return (takenDoses / expectedDoses).clamp(0.0, 1.0);
});

/// Medications notifier for CRUD operations
class MedicationsNotifier extends StateNotifier<AsyncValue<void>> {
  final FirebaseFirestore _firestore;
  final String? _userId;

  MedicationsNotifier(this._firestore, this._userId)
      : super(const AsyncValue.data(null));

  Future<void> addMedication(MedicationModel medication) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('medications')
          .add(medication.copyWith(userId: _userId).toFirestore());
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> updateMedication(MedicationModel medication) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('medications')
          .doc(medication.id)
          .update(medication.toFirestore());
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> deleteMedication(String medicationId) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('medications')
          .doc(medicationId)
          .delete();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> toggleMedicationActive(
      String medicationId, bool isActive) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('medications')
          .doc(medicationId)
          .update({
        'isActive': isActive,
        'updatedAt': Timestamp.now(),
      });
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> logDoseTaken(String medicationId, DateTime scheduledTime) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('medication_logs')
          .add({
        'medicationId': medicationId,
        'userId': _userId,
        'scheduledTime': Timestamp.fromDate(scheduledTime),
        'takenTime': Timestamp.now(),
        'wasTaken': true,
        'wasSkipped': false,
      });
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final medicationsNotifierProvider =
    StateNotifierProvider<MedicationsNotifier, AsyncValue<void>>((ref) {
  return MedicationsNotifier(
    ref.watch(firestoreProvider),
    ref.watch(currentUserProvider)?.uid,
  );
});

