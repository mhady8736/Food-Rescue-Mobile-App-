import 'package:intl/intl.dart';

import '../../../core/l10n/l10n.dart';
import '../../auth/domain/app_user.dart';

/// Profile texts built from a user (one place, so every screen says it the same way).
extension ProfileLabels on AppLocalizations {
  String roleName(UserRole role) => switch (role) {
    UserRole.donor => roleDonor,
    UserRole.receiver => roleReceiver,
    UserRole.admin => roleAdmin,
  };

  String userStatusName(UserStatus status) => switch (status) {
    UserStatus.active => userStatusActive,
    UserStatus.suspended => userStatusSuspended,
  };

  /// "★ 4.5 (3 reviews)", or "No reviews yet".
  String ratingSummary(AppUser user) {
    final average = user.ratingAverage;
    if (average == null) return noReviews;
    return reviewsSummary(user.ratingCount, ratingNumber(average));
  }

  /// One decimal, with this language's digits and decimal sign ("4.5", "٤٫٥").
  String ratingNumber(double average) => NumberFormat('0.0', localeName).format(average);

  /// "Member since March 2026".
  String memberSinceText(DateTime date) => memberSince(DateFormat.yMMMM(localeName).format(date.toLocal()));
}
