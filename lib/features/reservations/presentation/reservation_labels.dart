import 'package:intl/intl.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../donations/domain/donation.dart';
import '../../donations/presentation/donation_labels.dart';
import '../../notifications/domain/app_notification.dart';
import '../domain/reservation.dart';

/// Translated text for reservations and notifications.
extension ReservationLabels on AppLocalizations {
  String reservationStatus(ReservationStatus s) => switch (s) {
    ReservationStatus.pending => reservationStatusPending,
    ReservationStatus.confirmed => reservationStatusConfirmed,
    ReservationStatus.completed => reservationStatusCompleted,
    ReservationStatus.cancelled => reservationStatusCancelled,
  };

  /// "You cancelled it" / "Cancelled by the donor", seen from [myUid].
  String cancelledByText(Reservation r, String myUid) {
    final mine =
        (r.cancelledBy == CancelledBy.donor && r.isDonor(myUid)) ||
        (r.cancelledBy == CancelledBy.receiver && myUid == r.receiverId);
    if (mine) return cancelledByYou;
    return switch (r.cancelledBy) {
      CancelledBy.donor => cancelledByDonor,
      CancelledBy.receiver => cancelledByReceiver,
      CancelledBy.admin => cancelledByAdmin,
      null => reservationStatusCancelled,
    };
  }

  /// "6 bags of bakery & bread" (website: format.quantityOf). Lower case mid-sentence
  /// in English; Arabic has no capitals.
  String what(num qty, DonationUnit unit, FoodType food) {
    final foodText = foodType(food);
    return quantityOf(quantity(qty, unit), localeName == 'en' ? foodText.toLowerCase() : foodText);
  }

  /// The notification's sentence in the reader's language, from its type and params.
  String notificationText(AppNotification n) {
    final whatText = n.quantity != null && n.unit != null && n.foodType != null
        ? what(n.quantity!, n.unit!, n.foodType!)
        : '';
    final number = NumberFormat.decimalPattern(localeName);
    return switch (n.type) {
      NotificationType.reservationCreated => notifReservationCreated(n.name, whatText),
      NotificationType.reservationConfirmed => notifReservationConfirmed(n.name, whatText),
      NotificationType.reservationCompleted => notifReservationCompleted(n.name, whatText),
      NotificationType.reservationCancelled => notifReservationCancelled(n.name, whatText),
      NotificationType.reviewReceived => notifReviewReceived(n.name, number.format(n.rating ?? 0), whatText),
      NotificationType.donationRemoved => notifDonationRemoved(whatText),
      NotificationType.reservationRemoved => notifReservationRemoved(whatText),
      NotificationType.donationNearby => notifDonationNearby(number.format(n.km ?? 0), whatText, n.name),
    };
  }

  /// "Just now", "5 min ago", "3 hrs ago", then the date.
  String timeAgo(DateTime when, DateTime now) {
    final diff = now.difference(when);
    if (diff.inMinutes < 1) return justNow;
    if (diff.inMinutes < 60) return minutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return hoursAgo(diff.inHours);
    return dateTime(when);
  }
}

/// Badge colors: amber while it needs attention, mint once confirmed or done, red if cancelled.
BadgeTone reservationTone(ReservationStatus s) => switch (s) {
  ReservationStatus.pending => BadgeTone.warning,
  ReservationStatus.confirmed || ReservationStatus.completed => BadgeTone.success,
  ReservationStatus.cancelled => BadgeTone.danger,
};
