import '../../auth/domain/app_user.dart';
import '../../donations/domain/donation.dart';
import '../../reservations/domain/reservation.dart';

/// The counters at the top of the admin area (website: getAdminCounters).
class AdminCounters {
  const AdminCounters({required this.users, required this.donations, required this.reservations});

  final Map<UserRole, int> users;
  final Map<DonationStatus, int> donations;
  final Map<ReservationStatus, int> reservations;

  int get totalUsers => users.values.fold(0, (a, b) => a + b);
  int get totalDonations => donations.values.fold(0, (a, b) => a + b);
  int get totalReservations => reservations.values.fold(0, (a, b) => a + b);
}

/// Stored counts per status, with "available but past its expiry time" moved to expired.
/// [availableNow] is the count of available donations that have not expired yet.
Map<DonationStatus, int> liveDonationCounts(Map<DonationStatus, int> stored, {required int availableNow}) {
  final available = stored[DonationStatus.available] ?? 0;
  final pastExpiry = (available - availableNow).clamp(0, available);
  return {
    ...stored,
    DonationStatus.available: available - pastExpiry,
    DonationStatus.expired: (stored[DonationStatus.expired] ?? 0) + pastExpiry,
  };
}

/// Admin user list: search by name (or exact email), filter by role and status.
List<AppUser> filterUsers(List<AppUser> all, {String search = '', UserRole? role, UserStatus? status}) {
  final q = search.trim().toLowerCase();
  return [
    for (final u in all)
      if ((role == null || u.role == role) &&
          (status == null || u.status == status) &&
          (q.isEmpty || u.name.toLowerCase().contains(q)))
        u,
  ];
}

/// Admin donation list: search in food type, description, address and donor; filter by
/// status. "available" means available right now (expired ones show as expired).
List<Donation> filterDonations(
  List<Donation> all, {
  required DateTime now,
  String search = '',
  DonationStatus? status,
  String Function(FoodType)? foodTypeLabel,
}) {
  final words = search.trim().toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  return [
    for (final d in all)
      if ((status == null || d.statusAt(now) == status) &&
          words.every(
            [
              d.description,
              d.address,
              d.donorName,
              d.foodType.wire.replaceAll('_', ' '),
              ?foodTypeLabel?.call(d.foodType),
            ].join(' ').toLowerCase().contains,
          ))
        d,
  ];
}

/// Why an admin action can't be done (shown as a friendly message).
enum AdminProblem { cantSuspendSelf, alreadyRemoved, notFound }

/// Thrown before writing, so the admin sees the real reason and not "permission denied".
class AdminException implements Exception {
  const AdminException(this.problem);

  final AdminProblem problem;

  @override
  String toString() => 'AdminException(${problem.name})';
}
