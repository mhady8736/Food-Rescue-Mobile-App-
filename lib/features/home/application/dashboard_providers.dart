import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/session.dart';
import '../../auth/domain/app_user.dart';
import '../../reservations/data/reservation_repository.dart';

/// Completed pickups for the signed-in donor or receiver: a count query, read when the
/// dashboard opens (pull to refresh reloads it).
final completedPickupsProvider = FutureProvider<int>((ref) {
  final user = ref.watch(sessionProvider.select((s) => s.user));
  if (user == null) return 0;
  return ref.watch(reservationRepositoryProvider).countCompleted(user.uid, asDonor: user.role == UserRole.donor);
});
