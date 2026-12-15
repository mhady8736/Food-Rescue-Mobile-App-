import '../../../core/geo/geo.dart';
import '../../donations/domain/browse_filter.dart';
import '../../donations/domain/donation.dart';
import '../../reservations/domain/reservation.dart';

/// "Near me" on the receiver dashboard: the website's NEARBY_KM.
const nearbyKm = 10;

/// How many rows the dashboard lists show (the website shows 4 waiting and 6 nearest).
const dashboardPendingShown = 4;
const dashboardNearestShown = 6;

/// The donor's numbers, worked out from data the app already streams (no extra reads).
/// Same meanings as the website (lib/stats.ts getDonorDashboard).
class DonorDashboard {
  const DonorDashboard({required this.activeDonations, required this.pending, required this.hasDonations});

  /// Available (and not expired yet) or reserved right now.
  final int activeDonations;

  /// Reservations waiting for my confirmation, oldest first (they have waited longest).
  final List<Reservation> pending;

  /// False for a new donor: the dashboard then shows "post your first donation".
  final bool hasDonations;
}

/// A plain function of its inputs (also the time), so tests need no Firebase.
DonorDashboard donorDashboard({
  required List<Donation> donations,
  required List<Reservation> reservations,
  required DateTime now,
}) {
  final active = donations.where((d) {
    final s = d.statusAt(now);
    return s == DonationStatus.available || s == DonationStatus.reserved;
  }).length;
  final pending = reservations.where((r) => r.status == ReservationStatus.pending).toList()
    ..sort((a, b) => (a.reservedAt ?? now).compareTo(b.reservedAt ?? now));
  return DonorDashboard(activeDonations: active, pending: pending, hasDonations: donations.isNotEmpty);
}

/// The receiver's numbers (website: getReceiverDashboard).
class ReceiverDashboard {
  const ReceiverDashboard({required this.active, required this.nearbyCount, required this.nearest});

  /// My pending and confirmed reservations, newest first.
  final List<Reservation> active;

  /// With a location: available within [nearbyKm]. Without: everything available.
  final int nearbyCount;

  /// The closest available donations (or the soonest to expire, without a location).
  final List<BrowseItem> nearest;
}

/// Same idea as [donorDashboard]. It reuses the Browse sorting, so both pages agree.
ReceiverDashboard receiverDashboard({
  required List<Reservation> reservations,
  required List<Donation> available,
  required DateTime now,
  GeoPoint2? me,
}) {
  final all = browseResults(available, now: now, me: me);
  return ReceiverDashboard(
    active: reservations.where((r) => r.status.isActive).toList(),
    nearbyCount: me == null ? all.length : all.where((i) => i.km! <= nearbyKm).length,
    nearest: all.take(dashboardNearestShown).toList(),
  );
}
