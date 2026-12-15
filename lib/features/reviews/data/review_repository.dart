import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../notifications/domain/app_notification.dart';
import '../../reservations/domain/reservation.dart';
import '../domain/review.dart';

/// Reads and writes `reviews/{reservationId}` (docs/data-model.md, sections 5 and 11.2).
class ReviewRepository {
  ReviewRepository(this._db);

  final FirebaseFirestore _db;

  static const writeTimeout = Duration(seconds: 20);

  /// A public profile shows at most this many (the website shows 50 too).
  static const listLimit = 50;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('reviews');

  /// The reviews someone received, newest first. Index: revieweeId + createdAt desc.
  Stream<List<Review>> watchFor(String revieweeId) => _col
      .where('revieweeId', isEqualTo: revieweeId)
      .orderBy('createdAt', descending: true)
      .limit(listLimit)
      .snapshots()
      .map((snap) => [for (final doc in snap.docs) ?Review.fromMap(doc.id, doc.data())]);

  /// The review of one pickup (its id is the reservation id), or null.
  Stream<Review?> watchOne(String reservationId) =>
      _col.doc(reservationId).snapshots().map((doc) => doc.exists ? Review.fromMap(doc.id, doc.data()!) : null);

  /// The receiver rates the donor: ONE batch with the review, the donor's numbers, the
  /// reservation's `reviewed` flag and the donor's notification. firestore.rules accepts
  /// exactly this shape; the checks here only give a friendly message first.
  Future<void> rate({
    required Reservation reservation,
    required String uid,
    required String name,
    required int rating,
    String? comment,
  }) async {
    if (reservation.receiverId != uid) throw const ReviewException(ReviewProblem.notYours);
    if (reservation.status != ReservationStatus.completed) throw const ReviewException(ReviewProblem.notCompleted);
    if (reservation.reviewed) throw const ReviewException(ReviewProblem.alreadyRated);
    if (rating < ReviewLimits.minStars || rating > ReviewLimits.maxStars) throw ArgumentError.value(rating, 'rating');
    final text = comment?.trim() ?? '';
    if (text.length > ReviewLimits.commentMax) throw ArgumentError.value(comment, 'comment');

    final rid = reservation.id;
    final d = reservation.donation;
    final batch = _db.batch()
      ..set(_col.doc(rid), {
        'reservationId': rid,
        'donationId': reservation.donationId,
        'reviewerId': uid,
        'reviewerName': name,
        'revieweeId': reservation.donorId,
        'donationDescription': d.description,
        'rating': rating,
        'comment': text.isEmpty ? null : text,
        'createdAt': FieldValue.serverTimestamp(),
      })
      // `increment` keeps both when two receivers rate the same donor at once.
      ..update(_db.collection('users').doc(reservation.donorId), {
        'ratingTotal': FieldValue.increment(rating),
        'ratingCount': FieldValue.increment(1),
        'lastReviewId': rid,
      })
      ..update(_db.collection('reservations').doc(rid), {'reviewed': true})
      ..set(_db.collection('notifications').doc(AppNotification.idFor(rid, NotificationType.reviewReceived)), {
        'userId': reservation.donorId,
        'fromUserId': uid,
        'type': NotificationType.reviewReceived.wire,
        'params': {
          'name': name,
          'foodType': d.foodType.wire,
          'quantity': d.quantity,
          'unit': d.unit.name,
          'rating': rating,
        },
        'reservationId': rid,
        'donationId': reservation.donationId,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    try {
      await batch.commit().timeout(writeTimeout);
    } on FirebaseException catch (e) {
      // Rated from another phone a moment ago: say so instead of "not allowed".
      if (e.code == 'permission-denied') {
        final existing = await _col.doc(rid).get();
        if (existing.exists) throw const ReviewException(ReviewProblem.alreadyRated);
      }
      rethrow;
    }
  }
}

/// Reads reviews and sends a new one.
final reviewRepositoryProvider = Provider<ReviewRepository>((ref) => ReviewRepository(ref.watch(firestoreProvider)));
