import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/geo/geo.dart';
import '../../donations/domain/donation.dart';

/// `pending` → `confirmed` → `completed`, or `cancelled` from pending/confirmed
/// (docs/data-model.md, section 4; same as the website).
enum ReservationStatus {
  pending,
  confirmed,
  completed,
  cancelled;

  static ReservationStatus? tryParse(Object? value) {
    for (final s in values) {
      if (s.name == value) return s;
    }
    return null;
  }

  /// Still going on (the "Active" tab). The others are over (the "Past" tab).
  bool get isActive => this == pending || this == confirmed;
}

/// Who cancelled it.
enum CancelledBy {
  donor,
  receiver,
  admin;

  static CancelledBy? tryParse(Object? value) {
    for (final s in values) {
      if (s.name == value) return s;
    }
    return null;
  }
}

/// What the reservation keeps of the donation when it was reserved: the agreed
/// "what, where, when". The rules check it equals the real donation at that moment.
class DonationSnapshot {
  const DonationSnapshot({
    required this.foodType,
    required this.description,
    required this.quantity,
    required this.unit,
    required this.address,
    required this.location,
    required this.pickupStart,
    required this.pickupEnd,
    required this.expiryTime,
    this.imageUrl,
  });

  final FoodType foodType;
  final String description;
  final num quantity;
  final DonationUnit unit;
  final String? imageUrl;
  final String address;
  final GeoPoint2 location;
  final DateTime pickupStart;
  final DateTime pickupEnd;
  final DateTime expiryTime;

  /// Exactly the map the rules expect (`snapshotOf(d)` in firestore.rules), copied
  /// field by field from the donation document so every value is identical.
  static Map<String, Object?> fromDonationDoc(Map<String, dynamic> d) => {
    'foodType': d['foodType'],
    'description': d['description'],
    'quantity': d['quantity'],
    'unit': d['unit'],
    'imageUrl': d['imageUrl'],
    'address': d['address'],
    'location': d['location'],
    'pickupStart': d['pickupStart'],
    'pickupEnd': d['pickupEnd'],
    'expiryTime': d['expiryTime'],
  };

  static DonationSnapshot? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final foodType = FoodType.tryParse(raw['foodType']);
    final unit = DonationUnit.tryParse(raw['unit']);
    final loc = raw['location'];
    final start = raw['pickupStart'], end = raw['pickupEnd'], expiry = raw['expiryTime'];
    if (foodType == null ||
        unit == null ||
        loc is! GeoPoint ||
        start is! Timestamp ||
        end is! Timestamp ||
        expiry is! Timestamp ||
        raw['quantity'] is! num) {
      return null;
    }
    return DonationSnapshot(
      foodType: foodType,
      description: raw['description'] as String? ?? '',
      quantity: raw['quantity'] as num,
      unit: unit,
      imageUrl: raw['imageUrl'] as String?,
      address: raw['address'] as String? ?? '',
      location: GeoPoint2(loc.latitude, loc.longitude),
      pickupStart: start.toDate(),
      pickupEnd: end.toDate(),
      expiryTime: expiry.toDate(),
    );
  }
}

/// The steps a person can take on a reservation.
enum ReservationAction { confirm, complete, cancel }

/// `reservations/{id}` (docs/data-model.md, section 4).
class Reservation {
  const Reservation({
    required this.id,
    required this.donationId,
    required this.donorId,
    required this.receiverId,
    required this.donorName,
    required this.receiverName,
    required this.donation,
    required this.status,
    this.cancelledBy,
    this.reservedAt,
    this.confirmedAt,
    this.completedAt,
    this.cancelledAt,
    this.reviewed = false,
  });

  final String id;
  final String donationId;
  final String donorId;
  final String receiverId;
  final String donorName;
  final String receiverName;
  final DonationSnapshot donation;
  final ReservationStatus status;
  final CancelledBy? cancelledBy;

  /// null for a moment right after reserving (the server fills it in).
  final DateTime? reservedAt;
  final DateTime? confirmedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final bool reviewed;

  /// Returns null when the document is malformed, so one bad document can't break a list.
  static Reservation? fromMap(String id, Map<String, dynamic> d) {
    final status = ReservationStatus.tryParse(d['status']);
    final snapshot = DonationSnapshot.fromMap(d['donation']);
    if (status == null || snapshot == null) return null;
    DateTime? time(String key) => (d[key] as Timestamp?)?.toDate();
    return Reservation(
      id: id,
      donationId: d['donationId'] as String? ?? '',
      donorId: d['donorId'] as String? ?? '',
      receiverId: d['receiverId'] as String? ?? '',
      donorName: d['donorName'] as String? ?? '',
      receiverName: d['receiverName'] as String? ?? '',
      donation: snapshot,
      status: status,
      cancelledBy: CancelledBy.tryParse(d['cancelledBy']),
      reservedAt: time('reservedAt'),
      confirmedAt: time('confirmedAt'),
      completedAt: time('completedAt'),
      cancelledAt: time('cancelledAt'),
      reviewed: d['reviewed'] == true,
    );
  }

  bool isDonor(String uid) => uid == donorId;

  /// The person on the other side, seen from [uid].
  String otherId(String uid) => isDonor(uid) ? receiverId : donorId;
  String otherName(String uid) => isDonor(uid) ? receiverName : donorName;

  /// Website rule (canSeePhone): phones are shared only once the donor has confirmed.
  bool get phonesVisible => status == ReservationStatus.confirmed || status == ReservationStatus.completed;

  /// What [uid] may do now (the same table as the website's RULES and firestore.rules).
  List<ReservationAction> actionsFor(String uid) {
    final donor = isDonor(uid);
    if (!donor && uid != receiverId) return const [];
    return switch (status) {
      ReservationStatus.pending => [if (donor) ReservationAction.confirm, ReservationAction.cancel],
      ReservationStatus.confirmed => [if (donor) ReservationAction.complete, ReservationAction.cancel],
      ReservationStatus.completed || ReservationStatus.cancelled => const [],
    };
  }

  /// The donation's status after a cancel: back to available, or expired if its time passed.
  DonationStatus donationStatusAfterCancel(DateTime now) =>
      donation.expiryTime.isAfter(now) ? DonationStatus.available : DonationStatus.expired;
}

/// `reservations/{id}/contacts/{uid}`: a person's name and phone (null = none on file).
class ContactCard {
  const ContactCard({required this.name, this.phone});

  final String name;
  final String? phone;

  static ContactCard fromMap(Map<String, dynamic> d) =>
      ContactCard(name: d['name'] as String? ?? '', phone: d['phone'] as String?);
}

/// Why a reservation step could not be done, in words the app can translate.
enum ReservationProblem {
  /// Someone else reserved it first (or it was completed / removed).
  taken,

  /// The food has expired.
  expired,

  /// The donation or the reservation no longer exists.
  notFound,

  /// Less than a minute since this receiver's last reservation.
  tooSoon,

  /// The reservation was changed by the other side a moment ago.
  changed,
}

/// Thrown inside the transaction when the fresh data no longer allows the step.
class ReservationException implements Exception {
  const ReservationException(this.problem);

  final ReservationProblem problem;

  @override
  String toString() => 'ReservationException(${problem.name})';
}

/// One minute between two reservations by the same receiver (decision 11).
const reserveThrottle = Duration(minutes: 1);
