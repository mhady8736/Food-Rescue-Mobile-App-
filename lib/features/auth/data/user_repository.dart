import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/offline_exception.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/geo/geo.dart';
import '../../impact/data/impact_writes.dart';
import '../domain/app_user.dart';

/// Reads and writes the user documents (docs/data-model.md, section 2).
class UserRepository {
  UserRepository(this._db);

  final FirebaseFirestore _db;

  /// Writes with persistence off wait for the server, so without internet they would
  /// wait forever. After this long we report "no internet" instead.
  static const writeTimeout = Duration(seconds: 15);

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) => _db.collection('users').doc(uid);

  DocumentReference<Map<String, dynamic>> _privateDoc(String uid) => _userDoc(uid).collection('private').doc('profile');

  /// The public profile, live. `null` while it doesn't exist yet (a new Google account,
  /// or a sign-up that was interrupted before the profile was saved).
  ///
  /// Without internet Firestore answers from the cache, which says "missing" even for a
  /// profile that exists. That answer becomes an [OfflineException] (so the app shows
  /// "no connection, try again") instead of `null` (which would ask for the profile again).
  /// The stream keeps listening: when the server answers, the real profile arrives.
  Stream<AppUser?> watchUser(String uid) => _userDoc(uid)
      .snapshots(includeMetadataChanges: true)
      .map(
        (snap) => userFromSnapshot(uid, exists: snap.exists, fromCache: snap.metadata.isFromCache, data: snap.data()),
      );

  Stream<PrivateProfile?> watchPrivateProfile(String uid) =>
      _privateDoc(uid).snapshots().map((snap) => snap.exists ? PrivateProfile.fromMap(snap.data()!) : null);

  /// "Edit profile": the name (public) and the phone, address and saved location (private),
  /// in one batch. An empty phone or address, or a null location, removes it.
  /// Old donations and reservations keep the name they were made with (decision 7).
  Future<void> updateProfile({
    required String uid,
    required String name,
    String? phone,
    String? address,
    GeoPoint2? location,
  }) {
    String? clean(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();
    final batch = _db.batch()
      ..update(_userDoc(uid), {'name': name.trim()})
      ..update(_privateDoc(uid), {
        'phone': clean(phone),
        'address': clean(address),
        'location': location == null ? null : GeoPoint(location.lat, location.lng),
        'geohash': location == null ? null : encodeGeohash(location),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    return batch.commit().timeout(writeTimeout);
  }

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
      })
      // One more donor or receiver on the Impact page.
      ..setImpact(_db, ImpactWrites.joined(uid: uid, role: role));
    return batch.commit().timeout(writeTimeout);
  }
}

/// Turns one snapshot of `users/{uid}` into a profile, `null` (really missing), or an
/// [OfflineException] (missing, but only according to the cache).
@visibleForTesting
AppUser? userFromSnapshot(String uid, {required bool exists, required bool fromCache, Map<String, dynamic>? data}) {
  if (exists && data != null) return AppUser.fromMap(uid, data);
  if (fromCache) throw const OfflineException();
  return null;
}

/// Reads and writes the public and private profiles.
final userRepositoryProvider = Provider<UserRepository>((ref) => UserRepository(ref.watch(firestoreProvider)));
