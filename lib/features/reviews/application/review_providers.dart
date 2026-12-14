import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/review_repository.dart';
import '../domain/review.dart';

/// The reviews someone received, newest first (public profile).
final reviewsForProvider = StreamProvider.autoDispose.family<List<Review>, String>(
  (ref, uid) => ref.watch(reviewRepositoryProvider).watchFor(uid),
);

/// The review of one pickup ("You rated 4 stars"), or null.
final reviewProvider = StreamProvider.autoDispose.family<Review?, String>(
  (ref, reservationId) => ref.watch(reviewRepositoryProvider).watchOne(reservationId),
);
