import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../donations/domain/donation.dart';
import '../../impact/data/impact_writes.dart';
import '../../notifications/domain/app_notification.dart';
import '../domain/reservation.dart';

/// Reads and writes `reservations/{id}` and their contact cards.
///
/// Every step is ONE transaction that changes the reservation, the donation, the contact
/// card and the other side's notification together (docs/data-model.md, 11.3 and 11.4).
/// firestore.rules accepts only these exact shapes; the app repeats the checks just to
/// show friendly messages.
class ReservationRepository {
  ReservationRepository(this._db);

  final FirebaseFirestore _db;

  /// A transaction may retry a few times when two people act at once.
  static const writeTimeout = Duration(seconds: 20);

  /// Enough for every list we show (the website shows 200 too).
  static const listLimit = 200;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('reservations');
  DocumentReference<Map<String, dynamic>> _donation(String id) => _db.collection('donations').doc(id);
  DocumentReference<Map<String, dynamic>> _notification(String reservationId, NotificationType type) =>
      _db.collection('notifications').doc(AppNotification.idFor(reservationId, type));
  DocumentReference<Map<String, dynamic>> _private(String uid, String doc) =>
      _db.collection('users').doc(uid).collection('private').doc(doc);

  static List<Reservation> _parse(QuerySnapshot<Map<String, dynamic>> snap) => [
    for (final doc in snap.docs) ?Reservation.fromMap(doc.id, doc.data()),
  ];

  /// My reservations, newest first: as the donor (on my donations) or as the receiver.
  /// Index: donorId/receiverId + reservedAt desc.
  Stream<List<Reservation>> watchMine(String uid, {required bool asDonor}) => _col
      .where(asDonor ? 'donorId' : 'receiverId', isEqualTo: uid)
      .orderBy('reservedAt', descending: true)
      .limit(listLimit)
      .snapshots()
      .map(_parse);

  /// How many pickups were completed, as the donor or as the receiver (dashboard). A
  /// count query: about one read per 1000 counted, and right even past the list limit.
  Future<int> countCompleted(String uid, {required bool asDonor}) async {
    final snap = await _col
        .where(asDonor ? 'donorId' : 'receiverId', isEqualTo: uid)
        .where('status', isEqualTo: ReservationStatus.completed.name)
        .count()
        .get();
    return snap.count ?? 0;
  }

  Stream<Reservation?> watchOne(String id) =>
      _col.doc(id).snapshots().map((doc) => doc.exists ? Reservation.fromMap(doc.id, doc.data()!) : null);

  /// A receiver's reservations on one donation (to show "Your reservation" on it).
  Stream<List<Reservation>> watchMineForDonation(String receiverId, String donationId) => _col
      .where('receiverId', isEqualTo: receiverId)
      .where('donationId', isEqualTo: donationId)
      .snapshots()
      .map(_parse);

  /// Someone's card. Only readable for the other side once the donor has confirmed.
  Stream<ContactCard?> watchContact(String reservationId, String uid) => _col
      .doc(reservationId)
      .collection('contacts')
      .doc(uid)
      .snapshots()
      .map((doc) => doc.exists ? ContactCard.fromMap(doc.data()!) : null);

  /// The receiver reserves. Returns the new reservation id.
  ///
  /// One transaction (11.4): the reservation (pending), the donation (reserved), my
  /// contact card, the donor's notification, and the 1-minute throttle. If two receivers
  /// try at once, Firestore retries the slower transaction, which then sees "reserved"
  /// and stops with [ReservationProblem.taken].
  Future<String> reserve({required String donationId, required String uid, required String name}) async {
    final donationRef = _donation(donationId);
    final ref = _col.doc();
    final limitsRef = _private(uid, 'limits');
    final profileRef = _private(uid, 'profile');

    try {
      await _db
          .runTransaction<void>((tx) async {
            // All reads first (a Firestore rule for transactions).
            final donationSnap = await tx.get(donationRef);
            final limits = await tx.get(limitsRef);
            final profile = await tx.get(profileRef);

            final d = donationSnap.data();
            if (d == null) throw const ReservationException(ReservationProblem.notFound);
            final status = DonationStatus.tryParse(d['status']);
            final expiry = (d['expiryTime'] as Timestamp?)?.toDate();
            final now = DateTime.now();
            if (status == DonationStatus.expired ||
                (status == DonationStatus.available && expiry != null && !expiry.isAfter(now))) {
              throw const ReservationException(ReservationProblem.expired);
            }
            if (status != DonationStatus.available || d['activeReservationId'] != null) {
              throw const ReservationException(ReservationProblem.taken);
            }
            final last = (limits.data()?['lastReserveAt'] as Timestamp?)?.toDate();
            if (last != null && now.difference(last) < reserveThrottle) {
              throw const ReservationException(ReservationProblem.tooSoon);
            }

            final snapshot = DonationSnapshot.fromDonationDoc(d);
            tx
              ..set(ref, {
                'donationId': donationId,
                'donorId': d['donorId'],
                'receiverId': uid,
                'donorName': d['donorName'],
                'receiverName': name,
                'donation': snapshot,
                'status': ReservationStatus.pending.name,
                'cancelledBy': null,
                'reservedAt': FieldValue.serverTimestamp(),
                'confirmedAt': null,
                'completedAt': null,
                'cancelledAt': null,
                'reviewed': false,
              })
              ..update(donationRef, {
                'status': DonationStatus.reserved.name,
                'activeReservationId': ref.id,
                'updatedAt': FieldValue.serverTimestamp(),
              })
              ..set(ref.collection('contacts').doc(uid), {'name': name, 'phone': profile.data()?['phone']})
              ..set(
                _notification(ref.id, NotificationType.reservationCreated),
                _notificationData(
                  type: NotificationType.reservationCreated,
                  reservationId: ref.id,
                  donationId: donationId,
                  from: uid,
                  to: d['donorId'] as String,
                  name: name,
                  snapshot: snapshot,
                ),
              )
              ..set(limitsRef, {'lastReserveAt': FieldValue.serverTimestamp()});
          })
          .timeout(writeTimeout);
    } on FirebaseException catch (e) {
      // The rules said no. The usual reason is that someone was faster: check, so the
      // message can say "already reserved" instead of "not allowed".
      if (e.code == 'permission-denied') {
        final now = await donationRef.get(const GetOptions(source: Source.server));
        if (now.data()?['status'] != DonationStatus.available.name) {
          throw const ReservationException(ReservationProblem.taken);
        }
      }
      rethrow;
    }
    return ref.id;
  }

  /// Confirm, mark picked up, or cancel: one transaction each, with a notification for
  /// the other side. Reads the reservation again inside the transaction, so a change the
  /// other side made a moment ago is noticed ([ReservationProblem.changed]).
  Future<void> act(String reservationId, ReservationAction action, {required String uid, required String name}) {
    final ref = _col.doc(reservationId);
    final profileRef = _private(uid, 'profile');

    return _db
        .runTransaction<void>((tx) async {
          final snap = await tx.get(ref);
          final data = snap.data();
          final current = data == null ? null : Reservation.fromMap(snap.id, data);
          if (current == null) throw const ReservationException(ReservationProblem.notFound);
          if (!current.actionsFor(uid).contains(action)) {
            throw const ReservationException(ReservationProblem.changed);
          }
          final profile = action == ReservationAction.confirm ? await tx.get(profileRef) : null;

          final donationRef = _donation(current.donationId);
          final iAmDonor = current.isDonor(uid);
          final type = switch (action) {
            ReservationAction.confirm => NotificationType.reservationConfirmed,
            ReservationAction.complete => NotificationType.reservationCompleted,
            ReservationAction.cancel => NotificationType.reservationCancelled,
          };

          switch (action) {
            case ReservationAction.confirm:
              tx
                ..update(ref, {'status': ReservationStatus.confirmed.name, 'confirmedAt': FieldValue.serverTimestamp()})
                // Now that it is confirmed, the receiver may read the donor's phone.
                ..set(ref.collection('contacts').doc(uid), {'name': name, 'phone': profile?.data()?['phone']});
            case ReservationAction.complete:
              tx
                ..update(ref, {'status': ReservationStatus.completed.name, 'completedAt': FieldValue.serverTimestamp()})
                ..update(donationRef, {
                  'status': DonationStatus.completed.name,
                  'activeReservationId': null,
                  'updatedAt': FieldValue.serverTimestamp(),
                })
                // The Impact page: one more pickup, its food in its own unit, and today.
                ..setImpact(
                  _db,
                  ImpactWrites.completed(
                    reservationId: reservationId,
                    unit: current.donation.unit,
                    quantity: current.donation.quantity,
                    now: DateTime.now(),
                  ),
                );
            case ReservationAction.cancel:
              tx
                ..update(ref, {
                  'status': ReservationStatus.cancelled.name,
                  'cancelledBy': iAmDonor ? CancelledBy.donor.name : CancelledBy.receiver.name,
                  'cancelledAt': FieldValue.serverTimestamp(),
                })
                // Back to available, or expired if its time has passed (website rule).
                ..update(donationRef, {
                  'status': current.donationStatusAfterCancel(DateTime.now()).name,
                  'activeReservationId': null,
                  'updatedAt': FieldValue.serverTimestamp(),
                });
          }

          tx.set(
            _notification(reservationId, type),
            _notificationData(
              type: type,
              reservationId: reservationId,
              donationId: current.donationId,
              from: uid,
              to: current.otherId(uid),
              name: name,
              snapshot: data!['donation'] as Map<String, dynamic>,
            ),
          );
        })
        .timeout(writeTimeout);
  }

  /// The notification for the other side. `params` holds the values for the text, copied
  /// from the reservation's snapshot (the rules compare them).
  static Map<String, Object?> _notificationData({
    required NotificationType type,
    required String reservationId,
    required String donationId,
    required String from,
    required String to,
    required String name,
    required Map<String, Object?> snapshot,
  }) => {
    'userId': to,
    'fromUserId': from,
    'type': type.wire,
    'params': {
      'name': name,
      'foodType': snapshot['foodType'],
      'quantity': snapshot['quantity'],
      'unit': snapshot['unit'],
    },
    'reservationId': reservationId,
    'donationId': donationId,
    'isRead': false,
    'createdAt': FieldValue.serverTimestamp(),
  };
}

/// Every reservation step goes through here, so it is always one transaction.
final reservationRepositoryProvider = Provider<ReservationRepository>(
  (ref) => ReservationRepository(ref.watch(firestoreProvider)),
);
