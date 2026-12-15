import 'package:cloud_firestore/cloud_firestore.dart';

/// `reviews/{reservationId}` (docs/data-model.md, section 5): a receiver's stars for the
/// donor after a completed pickup. The id is the reservation id, so there is one per pickup.
class Review {
  const Review({
    required this.id,
    required this.donationId,
    required this.reviewerId,
    required this.reviewerName,
    required this.revieweeId,
    required this.donationDescription,
    required this.rating,
    this.comment,
    this.createdAt,
  });

  final String id;
  final String donationId;
  final String reviewerId;
  final String reviewerName;
  final String revieweeId;
  final String donationDescription;
  final int rating;
  final String? comment;
  final DateTime? createdAt;

  /// null when the document is broken (it is then skipped).
  static Review? fromMap(String id, Map<String, dynamic> d) {
    final rating = d['rating'];
    if (rating is! num || rating < 1 || rating > 5) return null;
    final comment = d['comment'];
    return Review(
      id: id,
      donationId: d['donationId'] as String? ?? '',
      reviewerId: d['reviewerId'] as String? ?? '',
      reviewerName: d['reviewerName'] as String? ?? '',
      revieweeId: d['revieweeId'] as String? ?? '',
      donationDescription: d['donationDescription'] as String? ?? '',
      rating: rating.toInt(),
      comment: comment is String && comment.trim().isNotEmpty ? comment : null,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Same limits as the website (lib/reviews.ts) and firestore.rules.
abstract final class ReviewLimits {
  static const minStars = 1;
  static const maxStars = 5;
  static const commentMax = 300;
}

/// Why a rating can't be sent (shown as a friendly message).
enum ReviewProblem { notCompleted, alreadyRated, notYours }

/// Thrown before writing, to show the real reason and not "permission denied".
class ReviewException implements Exception {
  const ReviewException(this.problem);

  final ReviewProblem problem;

  @override
  String toString() => 'ReviewException(${problem.name})';
}
