import '../../../core/geo/geo.dart';
import '../../donations/domain/donation.dart';

/// How many days the "pickups per day" chart shows (website: IMPACT_DAYS).
const impactDays = 30;

/// Area cells on the map: the first 5 geohash letters, a box of about 5 km x 5 km.
/// Never the exact address.
const areaPrecision = 5;

const _hour = 3600 * 1000;
const _day = 24 * _hour;

/// Day number in Cairo standard time (UTC+2), the key of `stats/impact.byDay`.
/// The rules work it out the same way from the server clock.
int dayNumber(DateTime t) => (t.millisecondsSinceEpoch + 2 * _hour) ~/ _day;

/// The calendar day (as a plain UTC date) of a day number, for chart labels.
DateTime dayDate(int day) => DateTime.fromMillisecondsSinceEpoch(day * _day, isUtc: true);

/// The map cell of a donation's geohash.
String areaOf(String geohash) => geohash.substring(0, areaPrecision);

/// Rescued food of one unit: never added to other units.
class RescuedAmount {
  const RescuedAmount(this.unit, this.quantity, this.pickups);

  final DonationUnit unit;
  final num quantity;
  final int pickups;
}

/// One map cell with how many donations were posted in it.
class AreaCount {
  const AreaCount(this.center, this.count);

  final GeoPoint2 center;
  final int count;
}

/// Everything the Impact page shows, read from ONE public document: `stats/impact`.
/// Every number is counted from real events (no estimates, no CO2, money or meals).
class ImpactStats {
  const ImpactStats({
    required this.completedPickups,
    required this.rescued,
    required this.byFoodType,
    required this.byDay,
    required this.areas,
    required this.donors,
    required this.receivers,
  });

  static const empty = ImpactStats(
    completedPickups: 0,
    rescued: [],
    byFoodType: {},
    byDay: {},
    areas: [],
    donors: 0,
    receivers: 0,
  );

  final int completedPickups;

  /// Most pickups first.
  final List<RescuedAmount> rescued;

  /// Donations posted per food type (minus deleted and removed ones).
  final Map<FoodType, int> byFoodType;

  /// Completed pickups per day number.
  final Map<int, int> byDay;
  final List<AreaCount> areas;

  /// Active accounts.
  final int donors;
  final int receivers;

  factory ImpactStats.fromMap(Map<String, dynamic>? d) {
    if (d == null) return empty;
    int count(Object? v) => v is num && v > 0 ? v.toInt() : 0;
    Map<String, dynamic> map(Object? v) => v is Map ? Map<String, dynamic>.from(v) : const {};

    final rescued = <RescuedAmount>[];
    for (final e in map(d['rescued']).entries) {
      final unit = DonationUnit.tryParse(e.key);
      final v = map(e.value);
      final q = v['quantity'];
      if (unit == null || q is! num || q <= 0) continue;
      // Round away floating-point noise (0.1 + 0.2), keep real decimals like 2.5 kg.
      rescued.add(RescuedAmount(unit, (q * 100).round() / 100, count(v['pickups'])));
    }
    rescued.sort((a, b) => b.pickups.compareTo(a.pickups));

    final areas = <AreaCount>[];
    for (final e in map(d['areas']).entries) {
      final n = count(e.value);
      final center = decodeGeohashCenter(e.key);
      if (n > 0 && center != null) areas.add(AreaCount(center, n));
    }

    return ImpactStats(
      completedPickups: count(d['completedPickups']),
      rescued: rescued,
      byFoodType: {
        for (final e in map(d['byFoodType']).entries)
          if (FoodType.tryParse(e.key) case final type? when count(e.value) > 0) type: count(e.value),
      },
      byDay: {for (final e in map(d['byDay']).entries) ?int.tryParse(e.key): count(e.value)},
      areas: areas,
      donors: count(d['donors']),
      receivers: count(d['receivers']),
    );
  }

  /// The last [impactDays] days, oldest first, ending today (missing days are 0).
  List<(int day, int count)> lastDays(DateTime now) {
    final today = dayNumber(now);
    return [for (var d = today - impactDays + 1; d <= today; d++) (d, byDay[d] ?? 0)];
  }

  /// Food types with at least one donation, most first.
  List<MapEntry<FoodType, int>> get foodTypesSorted =>
      byFoodType.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

  int get totalDonations => byFoodType.values.fold(0, (a, b) => a + b);
}
