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

class AdminException implements Exception {
  const AdminException(this.problem);

  final AdminProblem problem;

  @override
  String toString() => 'AdminException(${problem.name})';
}
