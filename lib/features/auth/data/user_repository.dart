import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../domain/app_user.dart';

/// Reads and writes the user documents (docs/data-model.md, section 2).
class UserRepository {
  UserRepository(this._db);

  final FirebaseFirestore _db;

  /// Writes with persistence off wait for the server, so without internet they would
  /// wait forever. After this long we report "no internet" instead.
  static const writeTimeout = Duration(seconds: 15);

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) => _db.collection('users').doc(uid);

  DocumentReference<Map<String, dynamic>> _privateDoc(String uid) =>
      _userDoc(uid).collection('private').doc('profile');

  /// The public profile, live. `null` while it doesn't exist yet (a new Google account,
  /// or a sign-up that was interrupted before the profile was saved).
  Stream<AppUser?> watchUser(String uid) => _userDoc(uid).snapshots().map(
    (snap) => snap.exists ? AppUser.fromMap(uid, snap.data()!) : null,
  );

  Stream<PrivateProfile?> watchPrivateProfile(String uid) => _privateDoc(uid).snapshots().map(
    (snap) => snap.exists ? PrivateProfile.fromMap(snap.data()!) : null,
  );

  /// Creates both documents in one batch, exactly in the shape `firestore.rules` accepts.
  /// [email] must be the Auth account's email (the rules compare them).
  Future<void> createProfile({
    required String uid,
    required String name,
    required UserRole role,
    required String email,
    String? phone,
  }) {
    if (!UserRole.selectable.contains(role)) {
      throw ArgumentError.value(role, 'role', 'Only donor or receiver can be chosen.');
    }
    final trimmedPhone = phone?.trim() ?? '';

    final batch = _db.batch()
      ..set(_userDoc(uid), {
        'name': name.trim(),
        'role': role.name,
        'status': UserStatus.active.name,
        'ratingTotal': 0,
        'ratingCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..set(_privateDoc(uid), {
        'email': email,
        if (trimmedPhone.isNotEmpty) 'phone': trimmedPhone,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    return batch.commit().timeout(writeTimeout);
  }
}

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.watch(firestoreProvider)),
);
