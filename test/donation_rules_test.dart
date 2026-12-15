// When a donation can be created, edited or deleted. firestore.rules checks the same things;
// these tests keep the app and the rules in step.

import 'package:flutter_test/flutter_test.dart';
import 'package:food_rescue/core/geo/geo.dart';
import 'package:food_rescue/features/donations/domain/donation.dart';

void main() {
  final now = DateTime(2026, 12, 14, 12);
  DateTime h(int hours) => now.add(Duration(hours: hours));

  group('checkDonationTimes (same rules as the website)', () {
    test('a correct donation has no errors', () {
      final r = checkDonationTimes(expiry: h(6), pickupStart: h(1), pickupEnd: h(3), now: now);
      expect((r.expiry, r.pickupEnd), (null, null));
    });

    test('pickup may end exactly when the food expires', () {
      final r = checkDonationTimes(expiry: h(3), pickupStart: h(1), pickupEnd: h(3), now: now);
      expect(r.pickupEnd, isNull);
    });

    test('expiry in the past', () {
      final r = checkDonationTimes(expiry: h(-1), pickupStart: h(-3), pickupEnd: h(-2), now: now);
      expect(r.expiry, TimeError.expiryFuture);
    });

    test('expiry exactly now is not in the future', () {
      final r = checkDonationTimes(expiry: now, pickupStart: h(-2), pickupEnd: h(-1), now: now);
      expect(r.expiry, TimeError.expiryFuture);
    });

    test('pickup end before (or equal to) pickup start', () {
      expect(
        checkDonationTimes(expiry: h(6), pickupStart: h(3), pickupEnd: h(2), now: now).pickupEnd,
        TimeError.pickupEndAfterStart,
      );
      expect(
        checkDonationTimes(expiry: h(6), pickupStart: h(3), pickupEnd: h(3), now: now).pickupEnd,
        TimeError.pickupEndAfterStart,
      );
    });

    test('pickup ending after the food expires', () {
      final r = checkDonationTimes(expiry: h(2), pickupStart: h(1), pickupEnd: h(3), now: now);
      expect(r.pickupEnd, TimeError.pickupBeforeExpiry);
    });
  });

  group('Donation status, edit and delete', () {
    Donation make({DonationStatus status = DonationStatus.available, int expiresIn = 5, String? rid}) => Donation(
      id: 'd1',
      donorId: 'u1',
      donorName: 'Mona',
      foodType: FoodType.bakery,
      description: 'Bread',
      quantity: 3,
      unit: DonationUnit.bags,
      expiryTime: h(expiresIn),
      pickupStart: h(expiresIn - 3),
      pickupEnd: h(expiresIn - 1),
      address: 'Zamalek',
      location: cairo,
      geohash: encodeGeohash(cairo),
      status: status,
      activeReservationId: rid,
    );

    test('available past its expiry time shows as expired', () {
      expect(make(expiresIn: -1).statusAt(now), DonationStatus.expired);
      expect(make().statusAt(now), DonationStatus.available);
    });

    test('edit only while available', () {
      expect(make().canEditAt(now), isTrue);
      expect(make(expiresIn: -1).canEditAt(now), isFalse);
      expect(make(status: DonationStatus.reserved, rid: 'r1').canEditAt(now), isFalse);
      expect(make(status: DonationStatus.completed).canEditAt(now), isFalse);
    });

    test('delete unless reserved', () {
      expect(make().canDeleteAt(now), isTrue);
      expect(make(expiresIn: -1).canDeleteAt(now), isTrue);
      expect(make(status: DonationStatus.completed).canDeleteAt(now), isTrue);
      expect(make(status: DonationStatus.reserved, rid: 'r1').canDeleteAt(now), isFalse);
      expect(make(status: DonationStatus.removed).canDeleteAt(now), isFalse);
    });

    test('the parsed enums match the website values', () {
      expect(FoodType.values.map((t) => t.wire), [
        'cooked_meals',
        'bakery',
        'fruits_vegetables',
        'dairy',
        'meat_poultry',
        'canned_goods',
        'dry_goods',
        'beverages',
        'other',
      ]);
      expect(DonationUnit.values.map((u) => u.name), ['meals', 'portions', 'kg', 'pieces', 'boxes', 'bags', 'liters']);
    });
  });

  group('geo', () {
    test('distance Cairo centre → Giza pyramids is about 12 km', () {
      expect(distanceKm(cairo, const GeoPoint2(29.9792, 31.1342)), closeTo(12.2, 0.5));
    });

    test('distance to itself is 0', () {
      expect(distanceKm(cairo, cairo), 0);
    });

    test('geohash matches the standard algorithm', () {
      // Reference values from the geohash spec / geohash.org.
      expect(encodeGeohash(const GeoPoint2(57.64911, 10.40744), precision: 11), 'u4pruydqqvj');
      expect(encodeGeohash(cairo), startsWith('stq4'));
      expect(encodeGeohash(cairo).length, 9);
    });
  });
}
