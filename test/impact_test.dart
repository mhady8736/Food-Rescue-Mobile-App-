// Impact numbers. The day key must match firestore.rules exactly, or the write is refused.

import 'package:flutter_test/flutter_test.dart';
import 'package:food_rescue/core/geo/geo.dart';
import 'package:food_rescue/features/admin/domain/admin_models.dart';
import 'package:food_rescue/features/auth/domain/app_user.dart';
import 'package:food_rescue/features/donations/domain/donation.dart';
import 'package:food_rescue/features/impact/data/impact_writes.dart';
import 'package:food_rescue/features/impact/domain/impact_stats.dart';

void main() {
  group('day numbers (Cairo standard time, UTC+2)', () {
    test('a day starts at midnight in Cairo, not in UTC', () {
      final lateUtc = DateTime.utc(2026, 12, 14, 21, 59); // 23:59 in Cairo
      final nextCairo = DateTime.utc(2026, 12, 14, 22, 1); // 00:01 in Cairo
      expect(dayNumber(nextCairo), dayNumber(lateUtc) + 1);
      expect(dayDate(dayNumber(lateUtc)), DateTime.utc(2026, 12, 14));
      expect(dayDate(dayNumber(nextCairo)), DateTime.utc(2026, 12, 15));
    });
  });

  group('reading stats/impact', () {
    final today = dayNumber(DateTime.now());
    final stats = ImpactStats.fromMap({
      'completedPickups': 5,
      'rescued': {
        'kg': {'quantity': 0.1 + 0.2 + 12, 'pickups': 2},
        'meals': {'quantity': 30, 'pickups': 3},
        'liters': {'quantity': 0, 'pickups': 0}, // nothing yet: left out
        'spoons': {'quantity': 3, 'pickups': 1}, // unknown unit: left out
      },
      'byFoodType': {'bakery': 4, 'dairy': 1, 'cooked_meals': 0, 'rocks': 9},
      'byDay': {'$today': 2, '${today - 3}': 1, '${today - 40}': 7},
      'areas': {'stq4s': 3, 'not!': 1},
      'donors': 2,
      'receivers': -1, // never shown below zero
    });

    test('units stay separate, most pickups first, decimals kept', () {
      expect(stats.rescued.map((r) => r.unit), [DonationUnit.meals, DonationUnit.kg]);
      expect(stats.rescued.last.quantity, 12.3);
    });

    test('food types: known ones with donations, most first', () {
      expect(stats.foodTypesSorted.map((e) => e.key), [FoodType.bakery, FoodType.dairy]);
      expect(stats.totalDonations, 5);
    });

    test('last 30 days, oldest first, missing days are 0, older days left out', () {
      final days = stats.lastDays(DateTime.now());
      expect(days, hasLength(impactDays));
      expect(days.last, (today, 2));
      expect(days[days.length - 4], (today - 3, 1));
      expect(days.fold(0, (a, d) => a + d.$2), 3);
    });

    test('areas become map points; bad cells and negative counts are ignored', () {
      expect(stats.areas, hasLength(1));
      expect(stats.areas.single.count, 3);
      expect(stats.receivers, 0);
      expect(stats.donors, 2);
    });

    test('a missing document is all zeros', () {
      expect(ImpactStats.fromMap(null).completedPickups, 0);
      expect(ImpactStats.fromMap(null).areas, isEmpty);
    });
  });

  group('geohash cells', () {
    test('the centre of a cell is inside that cell', () {
      const zamalek = GeoPoint2(30.0626, 31.2197);
      final cell = areaOf(encodeGeohash(zamalek));
      expect(cell, hasLength(5));
      final centre = decodeGeohashCenter(cell)!;
      expect(encodeGeohash(centre, precision: 5), cell);
      expect((centre.lat - zamalek.lat).abs(), lessThan(0.05));
      expect(decodeGeohashCenter('a!'), isNull);
    });
  });

  group('what the app writes (must match firestore.rules)', () {
    test('a completed pickup: its unit, its quantity, today', () {
      final now = DateTime.now();
      final w = ImpactWrites.completed(reservationId: 'r1', unit: DonationUnit.kg, quantity: 2.5, now: now);
      expect(w.keys, containsAll(['completedPickups', 'rescued', 'byDay', 'event']));
      expect((w['rescued']! as Map).keys, ['kg']);
      expect(w['event'], {'kind': 'complete', 'id': 'r1', 'day': '${dayNumber(now)}', 'area': null});
    });

    test('every event has all four keys, so a merge replaces the last one completely', () {
      for (final w in [
        ImpactWrites.gone(donationId: 'd1', foodType: FoodType.dairy, byAdmin: false),
        ImpactWrites.joined(uid: 'u1', role: UserRole.donor),
        ImpactWrites.retyped(donationId: 'd1', from: FoodType.dairy, to: FoodType.bakery),
      ]) {
        final event = w['event']! as Map<String, Object?>;
        expect(event.keys, unorderedEquals(['kind', 'id', 'day', 'area']));
        expect(event['day'], isNull);
        expect(event['area'], isNull);
      }
    });

    test('a new donation counts in its 5-letter area', () {
      final w = ImpactWrites.posted(donationId: 'd1', foodType: FoodType.bakery, geohash: 'stq4s3x1m');
      expect(w['event'], {'kind': 'post', 'id': 'd1', 'day': null, 'area': 'stq4s'});
    });
  });

  group('admin counters', () {
    test('available donations past their expiry count as expired', () {
      final live = liveDonationCounts({
        DonationStatus.available: 8,
        DonationStatus.expired: 1,
        DonationStatus.reserved: 2,
      }, availableNow: 5);
      expect(live[DonationStatus.available], 5);
      expect(live[DonationStatus.expired], 4);
      expect(live[DonationStatus.reserved], 2);
    });

    test('never negative, even if the numbers were read a moment apart', () {
      final live = liveDonationCounts({DonationStatus.available: 2}, availableNow: 3);
      expect(live[DonationStatus.available], 2);
      expect(live[DonationStatus.expired], 0);
    });
  });
}
