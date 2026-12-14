import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/session.dart';
import '../../auth/domain/app_user.dart';
import '../data/reservation_repository.dart';
import '../domain/reservation.dart';

/// My reservations, newest first, live: on my donations (donor) or the food I reserved
/// (receiver). The screen splits them into Active and Past.
final myReservationsProvider = StreamProvider<List<Reservation>>((ref) {
  final user = ref.watch(sessionProvider.select((s) => s.user));
  if (user == null) return Stream.value(const []);
  return ref.watch(reservationRepositoryProvider).watchMine(user.uid, asDonor: user.role == UserRole.donor);
});

/// One reservation, live. null = it doesn't exist (or isn't mine: the rules refuse it).
final reservationProvider = StreamProvider.autoDispose.family<Reservation?, String>(
  (ref, id) => ref.watch(reservationRepositoryProvider).watchOne(id),
);

/// The receiver's latest reservation on one donation, or null.
final myReservationForDonationProvider = StreamProvider.autoDispose.family<Reservation?, String>((ref, donationId) {
  final uid = ref.watch(sessionProvider.select((s) => s.authUser?.uid));
  if (uid == null) return Stream.value(null);
  return ref.watch(reservationRepositoryProvider).watchMineForDonation(uid, donationId).map((list) {
    if (list.isEmpty) return null;
    list.sort((a, b) => (b.reservedAt ?? DateTime(9999)).compareTo(a.reservedAt ?? DateTime(9999)));
    return list.first;
  });
});

/// Someone's contact card on a reservation. Only watch the other side's card once
/// [Reservation.phonesVisible] is true: before that the rules refuse it.
final contactProvider = StreamProvider.autoDispose.family<ContactCard?, (String reservationId, String uid)>(
  (ref, key) => ref.watch(reservationRepositoryProvider).watchContact(key.$1, key.$2),
);
