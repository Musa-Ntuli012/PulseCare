import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/appointment_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/providers/vitals_provider.dart';

/// Stream of user's appointments
final appointmentsStreamProvider = StreamProvider<List<AppointmentModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);

  final firestore = ref.watch(firestoreProvider);
  return firestore
      .collection('users')
      .doc(user.uid)
      .collection('appointments')
      .orderBy('dateTime', descending: false)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => AppointmentModel.fromFirestore(doc))
          .toList());
});

/// Upcoming appointments
final upcomingAppointmentsProvider = Provider<List<AppointmentModel>>((ref) {
  final appointments = ref.watch(appointmentsStreamProvider).valueOrNull ?? [];
  final now = DateTime.now();
  return appointments
      .where((a) =>
          a.dateTime.isAfter(now) && a.status == AppointmentStatus.upcoming)
      .toList();
});

/// Past appointments
final pastAppointmentsProvider = Provider<List<AppointmentModel>>((ref) {
  final appointments = ref.watch(appointmentsStreamProvider).valueOrNull ?? [];
  final now = DateTime.now();
  return appointments
      .where((a) =>
          a.dateTime.isBefore(now) ||
          a.status == AppointmentStatus.completed ||
          a.status == AppointmentStatus.cancelled)
      .toList();
});

/// Next appointment
final nextAppointmentProvider = Provider<AppointmentModel?>((ref) {
  final upcoming = ref.watch(upcomingAppointmentsProvider);
  if (upcoming.isEmpty) return null;
  return upcoming.first;
});

/// Appointments for a specific date
final appointmentsForDateProvider =
    Provider.family<List<AppointmentModel>, DateTime>((ref, date) {
  final appointments = ref.watch(appointmentsStreamProvider).valueOrNull ?? [];
  return appointments.where((a) {
    return a.dateTime.year == date.year &&
        a.dateTime.month == date.month &&
        a.dateTime.day == date.day;
  }).toList();
});

/// Days with appointments (for calendar markers)
final appointmentDaysProvider = Provider<Set<DateTime>>((ref) {
  final appointments = ref.watch(appointmentsStreamProvider).valueOrNull ?? [];
  return appointments
      .map((a) => DateTime(a.dateTime.year, a.dateTime.month, a.dateTime.day))
      .toSet();
});

/// Appointments notifier for CRUD operations
class AppointmentsNotifier extends StateNotifier<AsyncValue<void>> {
  final FirebaseFirestore _firestore;
  final String? _userId;

  AppointmentsNotifier(this._firestore, this._userId)
      : super(const AsyncValue.data(null));

  Future<void> addAppointment(AppointmentModel appointment) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('appointments')
          .add(appointment.copyWith(userId: _userId).toFirestore());
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> updateAppointment(AppointmentModel appointment) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('appointments')
          .doc(appointment.id)
          .update(appointment.toFirestore());
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> deleteAppointment(String appointmentId) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('appointments')
          .doc(appointmentId)
          .delete();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> updateAppointmentStatus(
      String appointmentId, AppointmentStatus status) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('appointments')
          .doc(appointmentId)
          .update({
        'status': status.name,
        'updatedAt': Timestamp.now(),
      });
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final appointmentsNotifierProvider =
    StateNotifierProvider<AppointmentsNotifier, AsyncValue<void>>((ref) {
  return AppointmentsNotifier(
    ref.watch(firestoreProvider),
    ref.watch(currentUserProvider)?.uid,
  );
});

