import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/providers/vitals_provider.dart';

/// Stream of current user's profile
final userProfileStreamProvider = StreamProvider<UserModel?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);

  final firestore = ref.watch(firestoreProvider);
  return firestore
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
});

/// Current user profile (cached)
final userProfileProvider = Provider<UserModel?>((ref) {
  return ref.watch(userProfileStreamProvider).valueOrNull;
});

/// User profile notifier for updates
class UserProfileNotifier extends StateNotifier<AsyncValue<void>> {
  final FirebaseFirestore _firestore;
  final String? _userId;

  UserProfileNotifier(this._firestore, this._userId)
      : super(const AsyncValue.data(null));

  Future<void> createProfile(UserModel user) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore
          .collection('users')
          .doc(_userId)
          .set(user.copyWith(id: _userId).toFirestore());
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> updateProfile(UserModel user) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore
          .collection('users')
          .doc(_userId)
          .update(user.toFirestore());
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> updateField(String field, dynamic value) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore.collection('users').doc(_userId).update({
        field: value,
        'updatedAt': Timestamp.now(),
      });
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> addEmergencyContact(EmergencyContact contact) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore.collection('users').doc(_userId).update({
        'emergencyContacts': FieldValue.arrayUnion([contact.toMap()]),
        'updatedAt': Timestamp.now(),
      });
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> removeEmergencyContact(EmergencyContact contact) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore.collection('users').doc(_userId).update({
        'emergencyContacts': FieldValue.arrayRemove([contact.toMap()]),
        'updatedAt': Timestamp.now(),
      });
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> updateHealthInsurance(HealthInsurance? insurance) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore.collection('users').doc(_userId).update({
        'healthInsurance': insurance?.toMap(),
        'updatedAt': Timestamp.now(),
      });
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> addAllergy(String allergy) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore.collection('users').doc(_userId).update({
        'allergies': FieldValue.arrayUnion([allergy]),
        'updatedAt': Timestamp.now(),
      });
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> removeAllergy(String allergy) async {
    if (_userId == null) return;

    try {
      state = const AsyncValue.loading();
      await _firestore.collection('users').doc(_userId).update({
        'allergies': FieldValue.arrayRemove([allergy]),
        'updatedAt': Timestamp.now(),
      });
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final userProfileNotifierProvider =
    StateNotifierProvider<UserProfileNotifier, AsyncValue<void>>((ref) {
  return UserProfileNotifier(
    ref.watch(firestoreProvider),
    ref.watch(currentUserProvider)?.uid,
  );
});

