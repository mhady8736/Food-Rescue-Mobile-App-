import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/session.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/app_user.dart';
import '../../donations/domain/donation.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';

/// True when the signed-in account carries the `admin` claim. The token is refreshed once,
/// so a claim given by the script a minute ago works without logging out.
final isAdminProvider = FutureProvider<bool>((ref) {
  final uid = ref.watch(sessionProvider.select((s) => s.authUser?.uid));
  if (uid == null) return false;
  return ref.watch(authRepositoryProvider).isAdmin(refresh: true);
});

/// The admin counters, read when the admin area opens (pull to refresh reloads them).
final adminCountersProvider = FutureProvider<AdminCounters>((ref) {
  ref.watch(sessionProvider.select((s) => s.authUser?.uid));
  return ref.watch(adminRepositoryProvider).counters();
});

/// The users table, live. It follows the signed-in account, so logging out closes the stream.
final adminUsersProvider = StreamProvider<List<AppUser>>((ref) {
  final uid = ref.watch(sessionProvider.select((s) => s.authUser?.uid));
  if (uid == null) return Stream.value(const []);
  return ref.watch(adminRepositoryProvider).watchUsers();
});

/// The donations table, live. Same as above: it closes on logout.
final adminDonationsProvider = StreamProvider<List<Donation>>((ref) {
  final uid = ref.watch(sessionProvider.select((s) => s.authUser?.uid));
  if (uid == null) return Stream.value(const []);
  return ref.watch(adminRepositoryProvider).watchDonations();
});
