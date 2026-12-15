import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/session.dart';
import '../data/donation_repository.dart';
import '../domain/donation.dart';

/// The donor's own donations, live (My donations tab).
final myDonationsProvider = StreamProvider<List<Donation>>((ref) {
  final uid = ref.watch(sessionProvider.select((s) => s.authUser?.uid));
  if (uid == null) return Stream.value(const []);
  return ref.watch(donationRepositoryProvider).watchMine(uid);
});

/// One donation, live (details and edit pages). null = it doesn't exist (any more).
final donationProvider = StreamProvider.autoDispose.family<Donation?, String>(
  (ref, id) => ref.watch(donationRepositoryProvider).watchOne(id),
);

/// Everything available right now, read once per login (Browse). Pull to refresh reloads it.
final availableDonationsProvider = FutureProvider<List<Donation>>((ref) {
  // A new login starts with a fresh list, not the one the last account loaded.
  final uid = ref.watch(sessionProvider.select((s) => s.authUser?.uid));
  if (uid == null) return const [];
  return ref.watch(donationRepositoryProvider).fetchAvailable(DateTime.now());
});

/// A donor's donations that can be reserved now (their public profile).
final availableDonationsOfProvider = StreamProvider.autoDispose.family<List<Donation>, String>(
  (ref, donorId) => ref.watch(donationRepositoryProvider).watchAvailableOf(donorId, DateTime.now()),
);
