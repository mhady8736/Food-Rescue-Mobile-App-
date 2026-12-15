import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../auth/domain/app_user.dart';
import '../../donations/domain/donation.dart';
import '../../impact/data/impact_writes.dart';
import '../../notifications/domain/app_notification.dart';
import '../../reservations/domain/reservation.dart';
import '../domain/admin_models.dart';

/// What the admin area reads and writes. Every write here is allowed by firestore.rules
/// ONLY with the `admin` custom claim (docs/data-model.md, 11.1), whatever the app shows.
class AdminRepository {
  AdminRepository(this._db);

  final FirebaseFirestore _db;

  static const writeTimeout = Duration(seconds: 20);

  /// Like the website's admin tables: the newest 200.
  static const listLimit = 200;

  /// Count queries: about one read per 1000 documents counted (section 8).
  Future<AdminCounters> counters({DateTime? at}) async {
    final now = at ?? DateTime.now();
    Future<int> count(String collection, String field, String value) async =>
        (await _db.collection(collection).where(field, isEqualTo: value).count().get()).count ?? 0;

    final users = {for (final r in UserRole.values) r: count('users', 'role', r.name)};
    final donations = {for (final s in DonationStatus.values) s: count('donations', 'status', s.name)};
    // Still "available" in the database but past its expiry time: show it as expired
    // (nothing changes it until someone opens it, like on the website).
    final stillGood = _db
        .collection('donations')
        .where('status', isEqualTo: DonationStatus.available.name)
        .where('expiryTime', isGreaterThan: Timestamp.fromDate(now))
        .count()
        .get();
    final reservations = {for (final s in ReservationStatus.values) s: count('reservations', 'status', s.name)};
    Future<Map<K, int>> all<K>(Map<K, Future<int>> m) async => {for (final e in m.entries) e.key: await e.value};
    final byStatus = await all(donations);
    return AdminCounters(
      users: await all(users),
      donations: liveDonationCounts(byStatus, availableNow: (await stillGood).count ?? 0),
      reservations: await all(reservations),
    );
  }

  /// Every user, newest first (public profiles only: no email or phone).
  Stream<List<AppUser>> watchUsers() => _db
      .collection('users')
      .orderBy('createdAt', descending: true)
      .limit(listLimit)
      .snapshots()
      .map((snap) => [for (final doc in snap.docs) AppUser.fromMap(doc.id, doc.data())]);

  /// Finds an account by its exact email (admins may read the private profiles).
  Future<AppUser?> findByEmail(String email) async {
    final hits = await _db
        .collectionGroup('private')
        .where('email', isEqualTo: email.trim().toLowerCase())
        .limit(1)
        .get();
    if (hits.docs.isEmpty) return null;
    final userRef = hits.docs.first.reference.parent.parent!;
    final user = await userRef.get();
    return user.exists ? AppUser.fromMap(user.id, user.data()!) : null;
  }

  /// Suspend or re-activate an account. Suspended users are blocked at once: every write
  /// rule reads their status. An admin can't suspend themselves (the rules agree).
  /// Donors and receivers also move the Impact page's "active" counts, in the same batch.
  Future<void> setStatus({required String adminUid, required AppUser user, required UserStatus status}) {
    if (user.uid == adminUid) throw const AdminException(AdminProblem.cantSuspendSelf);
    final batch = _db.batch()..update(_db.collection('users').doc(user.uid), {'status': status.name});
    if (user.status != status && UserRole.selectable.contains(user.role)) {
      batch.setImpact(
        _db,
        ImpactWrites.statusChanged(uid: user.uid, role: user.role, nowActive: status == UserStatus.active),
      );
    }
    return batch.commit().timeout(writeTimeout);
  }

  /// Every donation, any status, newest first.
  Stream<List<Donation>> watchDonations() => _db
      .collection('donations')
      .orderBy('createdAt', descending: true)
      .limit(listLimit)
      .snapshots()
      .map((snap) => [for (final doc in snap.docs) ?Donation.fromMap(doc.id, doc.data())]);

  /// "Remove" (website: removeDonation): the donation becomes `removed` (hidden from
  /// browsing, kept for history), its active reservation is cancelled by the admin, and
  /// the donor (and that receiver) are notified. One transaction.
  Future<void> removeDonation(String donationId) => _db
      .runTransaction((tx) async {
        final donationRef = _db.collection('donations').doc(donationId);
        final snap = await tx.get(donationRef);
        final data = snap.data();
        if (data == null) throw const AdminException(AdminProblem.notFound);
        if (data['status'] == DonationStatus.removed.name) throw const AdminException(AdminProblem.alreadyRemoved);

        final rid = data['activeReservationId'] as String?;
        if (rid != null) {
          final resRef = _db.collection('reservations').doc(rid);
          final r = Reservation.fromMap(rid, (await tx.get(resRef)).data() ?? const {});
          if (r != null && r.status.isActive) {
            tx
              ..update(resRef, {
                'status': ReservationStatus.cancelled.name,
                'cancelledBy': CancelledBy.admin.name,
                'cancelledAt': FieldValue.serverTimestamp(),
              })
              ..set(_notification('${rid}_${NotificationType.reservationRemoved.wire}'), {
                ..._notice(NotificationType.reservationRemoved, to: r.receiverId),
                'params': {
                  'foodType': r.donation.foodType.wire,
                  'quantity': r.donation.quantity,
                  'unit': r.donation.unit.name,
                },
                'reservationId': rid,
                'donationId': donationId,
              });
          }
        }
        tx
          ..update(donationRef, {
            'status': DonationStatus.removed.name,
            'activeReservationId': null,
            'updatedAt': FieldValue.serverTimestamp(),
          })
          ..set(_notification('${donationId}_${NotificationType.donationRemoved.wire}'), {
            ..._notice(NotificationType.donationRemoved, to: data['donorId'] as String),
            'params': {'foodType': data['foodType'], 'quantity': data['quantity'], 'unit': data['unit']},
            'reservationId': null,
            'donationId': donationId,
          });
        // Off the Impact page's food-type count.
        final type = FoodType.tryParse(data['foodType']);
        if (type != null) {
          tx.setImpact(_db, ImpactWrites.gone(donationId: donationId, foodType: type, byAdmin: true));
        }
      })
      .timeout(writeTimeout);

  DocumentReference<Map<String, dynamic>> _notification(String id) => _db.collection('notifications').doc(id);

  /// The fields every admin notice shares. No sender: it comes from "the admins".
  static Map<String, Object?> _notice(NotificationType type, {required String to}) => {
    'userId': to,
    'fromUserId': null,
    'type': type.wire,
    'isRead': false,
    'createdAt': FieldValue.serverTimestamp(),
  };
}

/// Used only by the admin pages. Having it gives no power: the rules check the claim.
final adminRepositoryProvider = Provider<AdminRepository>((ref) => AdminRepository(ref.watch(firestoreProvider)));
