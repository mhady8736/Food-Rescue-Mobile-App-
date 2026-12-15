// Browse page logic: filters, search, and "nearest first" sorting.

import 'package:flutter_test/flutter_test.dart';
import 'package:food_rescue/core/geo/geo.dart';
import 'package:food_rescue/features/donations/domain/browse_filter.dart';
import 'package:food_rescue/features/donations/domain/donation.dart';

void main() {
  final now = DateTime(2026, 12, 14, 12);

  Donation make(
    String id, {
    required GeoPoint2 at,
    FoodType type = FoodType.bakery,
    int expiresIn = 5,
    String description = 'Bread',
    DonationStatus status = DonationStatus.available,
  }) => Donation(
    id: id,
    donorId: 'u1',
    donorName: 'Mona Bakery',
    foodType: type,
    description: description,
    quantity: 3,
    unit: DonationUnit.bags,
    expiryTime: now.add(Duration(hours: expiresIn)),
    pickupStart: now,
    pickupEnd: now.add(const Duration(hours: 1)),
    address: 'Zamalek, Cairo',
    location: at,
    geohash: encodeGeohash(at),
    status: status,
  );

  // Distances from Cairo centre: tahrir ≈ 0.6 km, zamalek ≈ 2.4 km, maadi ≈ 11 km, giza ≈ 12 km.
  const tahrir = GeoPoint2(30.0444, 31.2414);
  const zamalek = GeoPoint2(30.0626, 31.2197);
  const maadi = GeoPoint2(29.9602, 31.2569);
  const pyramids = GeoPoint2(29.9792, 31.1342);

  final all = [
    make('maadi', at: maadi, expiresIn: 1, type: FoodType.cookedMeals, description: 'Koshary'),
    make('zamalek', at: zamalek, expiresIn: 9),
    make('tahrir', at: tahrir, expiresIn: 30, type: FoodType.dairy, description: 'Milk'),
    make('pyramids', at: pyramids, expiresIn: 2),
    make('old', at: tahrir, expiresIn: -1),
    make('taken', at: tahrir, status: DonationStatus.reserved),
  ];

  List<String> ids(List<BrowseItem> items) => [for (final i in items) i.donation.id];

  test('with a location: nearest first, expired and reserved hidden', () {
    final r = browseResults(all, now: now, me: cairo);
    expect(ids(r), ['tahrir', 'zamalek', 'maadi', 'pyramids']);
    expect(r.first.km, lessThan(1));
  });

  test('max distance keeps only the near ones', () {
    expect(ids(browseResults(all, now: now, me: cairo, maxKm: 2)), ['tahrir']);
    expect(ids(browseResults(all, now: now, me: cairo, maxKm: 5)), ['tahrir', 'zamalek']);
    expect(ids(browseResults(all, now: now, me: cairo, maxKm: 25)).length, 4);
  });

  test('without a location: soonest to expire first, distance ignored', () {
    final r = browseResults(all, now: now, maxKm: 2);
    expect(ids(r), ['maadi', 'pyramids', 'zamalek', 'tahrir']);
    expect(r.every((i) => i.km == null), isTrue);
  });

  test('food type filter', () {
    expect(ids(browseResults(all, now: now, foodType: FoodType.dairy)), ['tahrir']);
  });

  test('search looks in description, address, donor and food type (any language label)', () {
    expect(ids(browseResults(all, now: now, search: 'koshary')), ['maadi']);
    expect(ids(browseResults(all, now: now, search: 'mona')).length, 4);
    expect(ids(browseResults(all, now: now, search: 'cooked')), ['maadi']);
    expect(
      ids(browseResults(all, now: now, search: 'ألبان', foodTypeLabel: (t) => t == FoodType.dairy ? 'ألبان' : '')),
      ['tahrir'],
    );
    expect(browseResults(all, now: now, search: 'pizza'), isEmpty);
  });
}
