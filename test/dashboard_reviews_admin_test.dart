// Dashboard numbers, reviews and the admin lists.

import 'package:flutter_test/flutter_test.dart';
import 'package:food_rescue/core/geo/geo.dart';
import 'package:food_rescue/features/admin/domain/admin_models.dart';
import 'package:food_rescue/features/auth/domain/app_user.dart';
import 'package:food_rescue/features/donations/domain/donation.dart';
import 'package:food_rescue/features/home/domain/dashboard_stats.dart';
import 'package:food_rescue/features/reservations/domain/reservation.dart';
import 'package:food_rescue/features/reviews/domain/review.dart';

void main() {
  final now = DateTime(2026, 12, 14, 12);
  const cairo = GeoPoint2(30.0444, 31.2357);
  const near = GeoPoint2(30.0626, 31.2197); // about 2.5 km
  const far = GeoPoint2(30.5965, 32.2715); // Ismailia, about 115 km

  Donation donation(
    String id, {
    DonationStatus status = DonationStatus.available,
    int expiresIn = 5,
    GeoPoint2 at = near,
    String description = 'Bread',
  }) => Donation(
    id: id,
    donorId: 'd1',
    donorName: 'Mona Bakery',
    foodType: FoodType.bakery,
    description: description,
    quantity: 3,
    unit: DonationUnit.bags,
    expiryTime: now.add(Duration(hours: expiresIn)),
    pickupStart: now,
    pickupEnd: now.add(const Duration(hours: 1)),
    address: 'Zamalek',
    location: at,
    geohash: encodeGeohash(at),
    status: status,
  );

  Reservation reservation(String id, ReservationStatus status, {int minutesAgo = 0}) => Reservation(
    id: id,
    donationId: 'x$id',
    donorId: 'd1',
    receiverId: 'r1',
    donorName: 'Mona',
    receiverName: 'Omar',
    status: status,
    reservedAt: now.subtract(Duration(minutes: minutesAgo)),
    donation: DonationSnapshot(
      foodType: FoodType.bakery,
      description: 'Bread',
      quantity: 3,
      unit: DonationUnit.bags,
      address: 'Zamalek',
      location: near,
      pickupStart: now,
      pickupEnd: now.add(const Duration(hours: 1)),
      expiryTime: now.add(const Duration(hours: 5)),
    ),
  );

  group('donor dashboard', () {
    test('counts active donations and lists pending reservations oldest first', () {
      final data = donorDashboard(
        donations: [
          donation('a'),
          donation('b', status: DonationStatus.reserved),
          donation('c', expiresIn: -1), // expired: not active
          donation('d', status: DonationStatus.completed),
        ],
        reservations: [
          reservation('new', ReservationStatus.pending, minutesAgo: 5),
          reservation('old', ReservationStatus.pending, minutesAgo: 60),
          reservation('ok', ReservationStatus.confirmed),
        ],
        now: now,
      );
      expect(data.activeDonations, 2);
      expect(data.pending.map((r) => r.id), ['old', 'new']);
      expect(data.hasDonations, isTrue);
    });

    test('a new donor has nothing', () {
      final data = donorDashboard(donations: const [], reservations: const [], now: now);
      expect(data.activeDonations, 0);
      expect(data.pending, isEmpty);
      expect(data.hasDonations, isFalse);
    });
  });

  group('receiver dashboard', () {
    final available = [donation('near', at: near), donation('far', at: far, expiresIn: 1)];
    final reservations = [
      reservation('p', ReservationStatus.pending),
      reservation('c', ReservationStatus.confirmed),
      reservation('done', ReservationStatus.completed),
      reservation('x', ReservationStatus.cancelled),
    ];

    test('with a location: near me within 10 km, nearest first', () {
      final data = receiverDashboard(reservations: reservations, available: available, now: now, me: cairo);
      expect(data.active.map((r) => r.id), ['p', 'c']);
      expect(data.nearbyCount, 1);
      expect(data.nearest.map((i) => i.donation.id), ['near', 'far']);
    });

    test('without a location: everything available, soonest to expire first', () {
      final data = receiverDashboard(reservations: reservations, available: available, now: now);
      expect(data.nearbyCount, 2);
      expect(data.nearest.map((i) => i.donation.id), ['far', 'near']);
    });

    test('shows at most 6 donations', () {
      final many = [for (var i = 0; i < 9; i++) donation('d$i')];
      expect(receiverDashboard(reservations: const [], available: many, now: now).nearest, hasLength(6));
    });
  });

  group('ratings', () {
    test('average is total / count, none without reviews', () {
      const nobody = AppUser(uid: 'u', name: 'A', role: UserRole.donor, status: UserStatus.active);
      expect(nobody.ratingAverage, isNull);
      const rated = AppUser(
        uid: 'u',
        name: 'A',
        role: UserRole.donor,
        status: UserStatus.active,
        ratingTotal: 9,
        ratingCount: 2,
      );
      expect(rated.ratingAverage, 4.5);
    });

    Map<String, Object?> review({Object? rating = 4, Object? comment = 'Great'}) => {
      'reservationId': 'r1',
      'donationId': 'd1',
      'reviewerId': 'u2',
      'reviewerName': 'Omar',
      'revieweeId': 'u1',
      'donationDescription': 'Bread',
      'rating': rating,
      'comment': comment,
    };

    test('a review reads its fields', () {
      final r = Review.fromMap('r1', review())!;
      expect(r.rating, 4);
      expect(r.comment, 'Great');
      expect(r.reviewerName, 'Omar');
      expect(Review.fromMap('r1', review(comment: null))!.comment, isNull);
    });

    test('a review with an impossible rating is skipped', () {
      expect(Review.fromMap('r1', review(rating: 0)), isNull);
      expect(Review.fromMap('r1', review(rating: 6)), isNull);
      expect(Review.fromMap('r1', review(rating: 'five')), isNull);
    });
  });

  group('admin filters', () {
    const users = [
      AppUser(uid: '1', name: 'Mona Donor', role: UserRole.donor, status: UserStatus.active),
      AppUser(uid: '2', name: 'Omar Receiver', role: UserRole.receiver, status: UserStatus.suspended),
      AppUser(uid: '3', name: 'Sara Receiver', role: UserRole.receiver, status: UserStatus.active),
    ];

    test('users by name, role and status', () {
      expect(filterUsers(users).length, 3);
      expect(filterUsers(users, search: 'omar').single.uid, '2');
      expect(filterUsers(users, role: UserRole.receiver).length, 2);
      expect(filterUsers(users, role: UserRole.receiver, status: UserStatus.active).single.uid, '3');
    });

    test('donations by words and by status at this moment', () {
      final all = [
        donation('a', description: 'Fresh bread'),
        donation('b', description: 'Old cakes', expiresIn: -1),
        donation('c', status: DonationStatus.removed),
      ];
      expect(filterDonations(all, now: now, search: 'fresh').single.id, 'a');
      expect(filterDonations(all, now: now, status: DonationStatus.expired).single.id, 'b');
      expect(filterDonations(all, now: now, status: DonationStatus.removed).single.id, 'c');
      expect(filterDonations(all, now: now, search: 'zamalek bakery').length, 3);
    });

    test('counter totals', () {
      const c = AdminCounters(
        users: {UserRole.donor: 2, UserRole.receiver: 3},
        donations: {DonationStatus.available: 4},
        reservations: {},
      );
      expect(c.totalUsers, 5);
      expect(c.totalDonations, 4);
      expect(c.totalReservations, 0);
    });
  });
}
