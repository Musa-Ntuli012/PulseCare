import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/vital_model.dart';
import '../../auth/providers/auth_provider.dart';

/// Firestore instance provider
final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

/// Stream of user's vitals
final vitalsStreamProvider = StreamProvider<List<VitalModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);

  final firestore = ref.watch(firestoreProvider);
  return firestore
      .collection('users')
      .doc(user.uid)
      .collection('vitals')
      .orderBy('recordedAt', descending: true)
      .limit(50)
      .snapshots()
      .map((snapshot) =>
          snapshot.docs.map((doc) => VitalModel.fromFirestore(doc)).toList());
});

/// Latest vital signs
final latestVitalProvider = Provider<VitalModel?>((ref) {
  final vitals = ref.watch(vitalsStreamProvider).valueOrNull;
  if (vitals == null || vitals.isEmpty) return null;
  return vitals.first;
});

/// Today's vitals
final todayVitalsProvider = Provider<List<VitalModel>>((ref) {
  final vitals = ref.watch(vitalsStreamProvider).valueOrNull ?? [];
  final today = DateTime.now();
  return vitals.where((v) {
    return v.recordedAt.year == today.year &&
        v.recordedAt.month == today.month &&
        v.recordedAt.day == today.day;
  }).toList();
});

/// Weekly vitals for chart
final weeklyVitalsProvider = Provider<List<VitalModel>>((ref) {
  final vitals = ref.watch(vitalsStreamProvider).valueOrNull ?? [];
  final weekAgo = DateTime.now().subtract(const Duration(days: 7));
  return vitals.where((v) => v.recordedAt.isAfter(weekAgo)).toList();
});

/// Vitals notifier for CRUD operations
class VitalsNotifier extends StateNotifier<AsyncValue<void>> {
  final FirebaseFirestore _firestore;
  final String? _userId;

  VitalsNotifier(this._firestore, this._userId)
      : super(const AsyncValue.data(null));

  Future<void> addVital(VitalModel vital) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('vitals')
          .add(vital.copyWith(userId: _userId).toFirestore());
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> updateVital(VitalModel vital) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('vitals')
          .doc(vital.id)
          .update(vital.toFirestore());
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> deleteVital(String vitalId) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('vitals')
          .doc(vitalId)
          .delete();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final vitalsNotifierProvider =
    StateNotifierProvider<VitalsNotifier, AsyncValue<void>>((ref) {
  return VitalsNotifier(
    ref.watch(firestoreProvider),
    ref.watch(currentUserProvider)?.uid,
  );
});

/// Vitals statistics provider
class VitalsStats {
  final double? avgHeartRate;
  final double? avgSystolic;
  final double? avgDiastolic;
  final double? avgFatigue;
  final int totalReadings;
  final int abnormalReadings;

  const VitalsStats({
    this.avgHeartRate,
    this.avgSystolic,
    this.avgDiastolic,
    this.avgFatigue,
    this.totalReadings = 0,
    this.abnormalReadings = 0,
  });
}

final vitalsStatsProvider = Provider<VitalsStats>((ref) {
  final vitals = ref.watch(weeklyVitalsProvider);
  if (vitals.isEmpty) return const VitalsStats();

  final heartRates = vitals.where((v) => v.heartRate != null).toList();
  final bloodPressures =
      vitals.where((v) => v.systolic != null && v.diastolic != null).toList();
  final fatigues = vitals.where((v) => v.fatigueLevel != null).toList();

  double? avgHr;
  double? avgSys;
  double? avgDia;
  double? avgFat;

  if (heartRates.isNotEmpty) {
    avgHr = heartRates.map((v) => v.heartRate!).reduce((a, b) => a + b) /
        heartRates.length;
  }

  if (bloodPressures.isNotEmpty) {
    avgSys = bloodPressures.map((v) => v.systolic!).reduce((a, b) => a + b) /
        bloodPressures.length;
    avgDia = bloodPressures.map((v) => v.diastolic!).reduce((a, b) => a + b) /
        bloodPressures.length;
  }

  if (fatigues.isNotEmpty) {
    avgFat = fatigues.map((v) => v.fatigueLevel!).reduce((a, b) => a + b) /
        fatigues.length;
  }

  // Count abnormal readings
  int abnormal = 0;
  for (final v in vitals) {
    if (v.heartRateStatus == HeartRateStatus.high ||
        v.heartRateStatus == HeartRateStatus.low ||
        v.bloodPressureStatus == BloodPressureStatus.high ||
        v.bloodPressureStatus == BloodPressureStatus.low) {
      abnormal++;
    }
  }

  return VitalsStats(
    avgHeartRate: avgHr,
    avgSystolic: avgSys,
    avgDiastolic: avgDia,
    avgFatigue: avgFat,
    totalReadings: vitals.length,
    abnormalReadings: abnormal,
  );
});

