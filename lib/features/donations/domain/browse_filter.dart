import '../../../core/geo/geo.dart';
import 'donation.dart';

/// One row of the browse list: the donation and how far it is (null = we don't
/// know where the phone is).
class BrowseItem {
  const BrowseItem(this.donation, this.km);

  final Donation donation;
  final double? km;
}

/// The distances a receiver can choose (km). The website's "near you" uses 10.
const browseDistances = [2, 5, 10, 25];
const defaultBrowseKm = 10;

/// Filters and sorts on the phone (docs/data-model.md, section 7):
/// * only donations that are still available right now;
/// * food type, and search text in the description, address, donor name or food type;
/// * with a location: within [maxKm] and nearest first;
/// * without one: soonest to expire first, and the distance filter is ignored.
List<BrowseItem> browseResults(
  List<Donation> all, {
  required DateTime now,
  GeoPoint2? me,
  FoodType? foodType,
  String search = '',
  int? maxKm,
  String Function(FoodType)? foodTypeLabel,
}) {
  final words = search.trim().toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

  bool matches(Donation d) {
    if (words.isEmpty) return true;
    final haystack = [
      d.description,
      d.address,
      d.donorName,
      d.foodType.wire.replaceAll('_', ' '),
      ?foodTypeLabel?.call(d.foodType),
    ].join(' ').toLowerCase();
    return words.every(haystack.contains);
  }

  final items = <BrowseItem>[];
  for (final d in all) {
    if (d.statusAt(now) != DonationStatus.available || d.activeReservationId != null) continue;
    if (foodType != null && d.foodType != foodType) continue;
    if (!matches(d)) continue;
    final km = me == null ? null : distanceKm(me, d.location);
    if (km != null && maxKm != null && km > maxKm) continue;
    items.add(BrowseItem(d, km));
  }

  items.sort((a, b) {
    if (a.km != null && b.km != null && a.km != b.km) return a.km!.compareTo(b.km!);
    return a.donation.expiryTime.compareTo(b.donation.expiryTime);
  });
  return items;
}
