import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/status_badge.dart';
import '../domain/donation.dart';

/// Turns donation values into translated text, the same way the website's
/// format.ts does: "3 bags", "Expires in 5 hrs", "Fri 28 Nov, 6:00 PM – 9:00 PM".
extension DonationLabels on AppLocalizations {
  String foodType(FoodType t) => switch (t) {
    FoodType.cookedMeals => foodTypeCookedMeals,
    FoodType.bakery => foodTypeBakery,
    FoodType.fruitsVegetables => foodTypeFruitsVegetables,
    FoodType.dairy => foodTypeDairy,
    FoodType.meatPoultry => foodTypeMeatPoultry,
    FoodType.cannedGoods => foodTypeCannedGoods,
    FoodType.dryGoods => foodTypeDryGoods,
    FoodType.beverages => foodTypeBeverages,
    FoodType.other => foodTypeOther,
  };

  String unit(DonationUnit u, num count) => switch (u) {
    DonationUnit.meals => unitMeals(count),
    DonationUnit.portions => unitPortions(count),
    DonationUnit.kg => unitKg(count),
    DonationUnit.pieces => unitPieces(count),
    DonationUnit.boxes => unitBoxes(count),
    DonationUnit.bags => unitBags(count),
    DonationUnit.liters => unitLiters(count),
  };

  /// "3 bags", "1.5 kg".
  String quantity(num qty, DonationUnit u) =>
      '${NumberFormat('#,##0.##', localeName).format(qty)} ${unit(u, qty)}';

  String status(DonationStatus s) => switch (s) {
    DonationStatus.available => statusAvailable,
    DonationStatus.reserved => statusReserved,
    DonationStatus.completed => statusCompleted,
    DonationStatus.expired => statusExpired,
    DonationStatus.removed => statusRemoved,
  };

  /// "Expires in 5 hrs", "Expires in 2 days", "Expires in < 1 hr", "Expired".
  String expiresIn(DateTime expiry, DateTime now) {
    final hours = expiry.difference(now).inMinutes / 60;
    if (hours <= 0) return timeExpired;
    if (hours < 1) return expiresSoon;
    if (hours < 48) return expiresInHours(hours.floor());
    return expiresInDays((hours / 24).floor());
  }

  /// "350 m", "4.2 km", "12 km".
  String distance(double km) {
    if (km < 1) return metersAway((km * 1000 / 10).round() * 10);
    final text = km < 10 ? NumberFormat('0.0', localeName).format(km) : km.round().toString();
    return kmAway(text);
  }

  /// "Fri 28 Nov, 6:00 PM".
  String dateTime(DateTime d) => DateFormat('EEE d MMM, h:mm a', localeName).format(d.toLocal());

  /// "Fri 28 Nov, 6:00 PM – 9:00 PM" (both full dates if it spans two days).
  String pickupRange(DateTime start, DateTime end) {
    final s = start.toLocal(), e = end.toLocal();
    final sameDay = s.year == e.year && s.month == e.month && s.day == e.day;
    final endText = sameDay ? DateFormat('h:mm a', localeName).format(e) : dateTime(e);
    return '${dateTime(s)} – $endText';
  }

  String timeError(TimeError e) => switch (e) {
    TimeError.expiryFuture => expiryFuture,
    TimeError.pickupEndAfterStart => pickupEndAfterStart,
    TimeError.pickupBeforeExpiry => pickupBeforeExpiry,
  };
}

/// Badge color per status: mint = available, amber = reserved/completed, red = expired/removed.
BadgeTone toneFor(DonationStatus s) => switch (s) {
  DonationStatus.available => BadgeTone.success,
  DonationStatus.reserved || DonationStatus.completed => BadgeTone.warning,
  DonationStatus.expired || DonationStatus.removed => BadgeTone.danger,
};

/// An icon per food type, used when the donation has no photo.
IconData iconFor(FoodType t) => switch (t) {
  FoodType.cookedMeals => Icons.restaurant,
  FoodType.bakery => Icons.bakery_dining,
  FoodType.fruitsVegetables => Icons.eco,
  FoodType.dairy => Icons.egg_alt_outlined,
  FoodType.meatPoultry => Icons.set_meal_outlined,
  FoodType.cannedGoods => Icons.inventory_2_outlined,
  FoodType.dryGoods => Icons.rice_bowl_outlined,
  FoodType.beverages => Icons.local_drink_outlined,
  FoodType.other => Icons.fastfood_outlined,
};
