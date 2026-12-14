import 'package:cloud_firestore/cloud_firestore.dart';

import '../../donations/domain/donation.dart';

/// The kinds of notification (same names as the website). Only the reservation ones are
/// written for now; the others wait for reviews, admins and Cloud Functions.
enum NotificationType {
  reservationCreated('reservation_created'),
  reservationConfirmed('reservation_confirmed'),
  reservationCompleted('reservation_completed'),
  reservationCancelled('reservation_cancelled'),
  reviewReceived('review_received'),
  donationRemoved('donation_removed'),
  reservationRemoved('reservation_removed'),
  donationNearby('donation_nearby');

  const NotificationType(this.wire);

  final String wire;

  static NotificationType? tryParse(Object? value) {
    for (final t in values) {
      if (t.wire == value) return t;
    }
    return null;
  }
}

/// `notifications/{id}` (docs/data-model.md, section 6). The text is not stored: it is
/// built on the phone from [type] and [params], in the reader's own language.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.name,
    required this.isRead,
    this.fromUserId,
    this.foodType,
    this.quantity,
    this.unit,
    this.rating,
    this.km,
    this.reservationId,
    this.donationId,
    this.createdAt,
  });

  final String id;
  final String userId;
  final String? fromUserId;
  final NotificationType type;

  /// From `params`: who did it, and what.
  final String name;
  final FoodType? foodType;
  final num? quantity;
  final DonationUnit? unit;
  final num? rating;
  final num? km;

  final String? reservationId;
  final String? donationId;
  final bool isRead;

  /// null for a moment right after it is written (the server fills it in).
  final DateTime? createdAt;

  /// null for an unknown type (written by a newer app), so it is simply skipped.
  static AppNotification? fromMap(String id, Map<String, dynamic> d) {
    final type = NotificationType.tryParse(d['type']);
    if (type == null) return null;
    final params = d['params'] is Map ? d['params'] as Map : const {};
    return AppNotification(
      id: id,
      userId: d['userId'] as String? ?? '',
      fromUserId: d['fromUserId'] as String?,
      type: type,
      name: params['name'] as String? ?? '',
      foodType: FoodType.tryParse(params['foodType']),
      quantity: params['quantity'] as num?,
      unit: DonationUnit.tryParse(params['unit']),
      rating: params['rating'] as num?,
      km: params['km'] as num?,
      reservationId: d['reservationId'] as String?,
      donationId: d['donationId'] as String?,
      isRead: d['isRead'] == true,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  /// The deterministic id: one notification per event (section 11.3).
  static String idFor(String reservationId, NotificationType type) => '${reservationId}_${type.wire}';
}
