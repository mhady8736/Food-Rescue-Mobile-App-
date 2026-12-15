// Reservation steps, what each side may do, and the timeline.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_rescue/core/errors/error_messages.dart';
import 'package:food_rescue/core/l10n/generated/app_localizations_ar.dart';
import 'package:food_rescue/core/l10n/generated/app_localizations_en.dart';
import 'package:food_rescue/features/donations/domain/donation.dart';
import 'package:food_rescue/features/notifications/domain/app_notification.dart';
import 'package:food_rescue/features/reservations/domain/reservation.dart';
import 'package:food_rescue/features/reservations/presentation/reservation_labels.dart';
import 'package:food_rescue/features/reservations/presentation/widgets/status_timeline.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  final now = DateTime(2026, 12, 14, 12);
  Timestamp ts(int hours) => Timestamp.fromDate(now.add(Duration(hours: hours)));

  Map<String, dynamic> donationDoc({int expiryHours = 6}) => {
    'donorId': 'alice',
    'donorName': 'Alice',
    'foodType': 'bakery',
    'description': 'Fresh bread',
    'quantity': 6,
    'unit': 'bags',
    'imageUrl': 'https://res.cloudinary.com/hfjoihyp/image/upload/v1/abc.jpg',
    'imagePublicId': 'abc',
    'address': '12 Nile St',
    'location': const GeoPoint(30.06, 31.22),
    'geohash': 'stq4s3x1m',
    'pickupStart': ts(1),
    'pickupEnd': ts(3),
    'expiryTime': ts(expiryHours),
    'status': 'available',
  };

  Reservation reservation(ReservationStatus status, {int expiryHours = 6, String? cancelledBy}) =>
      Reservation.fromMap('r1', {
        'donationId': 'd1',
        'donorId': 'alice',
        'receiverId': 'bob',
        'donorName': 'Alice',
        'receiverName': 'Bob',
        'donation': DonationSnapshot.fromDonationDoc(donationDoc(expiryHours: expiryHours)),
        'status': status.name,
        'cancelledBy': cancelledBy,
        'reservedAt': ts(-2),
        'confirmedAt': status == ReservationStatus.pending ? null : ts(-1),
        'reviewed': false,
      })!;

  group('the donation snapshot', () {
    test('keeps exactly the fields the rules compare (snapshotOf in firestore.rules)', () {
      final snap = DonationSnapshot.fromDonationDoc(donationDoc());
      expect(snap.keys.toSet(), {
        'foodType',
        'description',
        'quantity',
        'unit',
        'imageUrl',
        'address',
        'location',
        'pickupStart',
        'pickupEnd',
        'expiryTime',
      });
      expect(snap['quantity'], 6);
    });

    test('a donation without a photo stores imageUrl: null (the rules expect it)', () {
      final doc = donationDoc()..remove('imageUrl');
      final snap = DonationSnapshot.fromDonationDoc(doc);
      expect(snap.containsKey('imageUrl'), isTrue);
      expect(snap['imageUrl'], isNull);
    });

    test('a malformed reservation is skipped instead of breaking the list', () {
      expect(Reservation.fromMap('x', {'status': 'pending'}), isNull);
      expect(
        Reservation.fromMap('x', {'status': 'weird', 'donation': DonationSnapshot.fromDonationDoc(donationDoc())}),
        isNull,
      );
    });
  });

  group('who may do what (website RULES = firestore.rules)', () {
    test('pending: the donor confirms or cancels, the receiver cancels', () {
      final r = reservation(ReservationStatus.pending);
      expect(r.actionsFor('alice'), [ReservationAction.confirm, ReservationAction.cancel]);
      expect(r.actionsFor('bob'), [ReservationAction.cancel]);
    });

    test('confirmed: the donor marks picked up or cancels, the receiver cancels', () {
      final r = reservation(ReservationStatus.confirmed);
      expect(r.actionsFor('alice'), [ReservationAction.complete, ReservationAction.cancel]);
      expect(r.actionsFor('bob'), [ReservationAction.cancel]);
    });

    test('completed and cancelled are final', () {
      expect(reservation(ReservationStatus.completed).actionsFor('alice'), isEmpty);
      expect(reservation(ReservationStatus.cancelled).actionsFor('bob'), isEmpty);
    });

    test('a stranger can do nothing', () {
      expect(reservation(ReservationStatus.pending).actionsFor('dora'), isEmpty);
    });

    test('phones are visible only once confirmed (and after pickup)', () {
      expect(reservation(ReservationStatus.pending).phonesVisible, isFalse);
      expect(reservation(ReservationStatus.confirmed).phonesVisible, isTrue);
      expect(reservation(ReservationStatus.completed).phonesVisible, isTrue);
      expect(reservation(ReservationStatus.cancelled).phonesVisible, isFalse);
    });

    test('after a cancel the donation is available again, or expired if its time has passed', () {
      expect(reservation(ReservationStatus.pending).donationStatusAfterCancel(now), DonationStatus.available);
      // The snapshot's expiry was 1 hour before "now + 2 hours".
      expect(
        reservation(
          ReservationStatus.pending,
          expiryHours: 1,
        ).donationStatusAfterCancel(now.add(const Duration(hours: 2))),
        DonationStatus.expired,
      );
    });

    test('the other side is seen from each person', () {
      final r = reservation(ReservationStatus.pending);
      expect(r.otherName('alice'), 'Bob');
      expect(r.otherName('bob'), 'Alice');
      expect(r.otherId('bob'), 'alice');
    });
  });

  group('texts', () {
    final en = AppLocalizationsEn();
    final ar = AppLocalizationsAr();

    AppNotification note(NotificationType type) => AppNotification.fromMap(AppNotification.idFor('r1', type), {
      'userId': 'alice',
      'fromUserId': 'bob',
      'type': type.wire,
      'params': {'name': 'Bob', 'foodType': 'bakery', 'quantity': 6, 'unit': 'bags'},
      'reservationId': 'r1',
      'donationId': 'd1',
      'isRead': false,
    })!;

    test('the notification id is {reservationId}_{type}', () {
      expect(AppNotification.idFor('r1', NotificationType.reservationConfirmed), 'r1_reservation_confirmed');
    });

    test('notification text is built in the reader\'s language (like the website)', () {
      expect(
        en.notificationText(note(NotificationType.reservationCreated)),
        'Bob reserved your 6 bags of bakery & bread. Please confirm it.',
      );
      expect(ar.notificationText(note(NotificationType.reservationCancelled)), contains('ألغى Bob حجز'));
    });

    test('an unknown notification type is skipped', () {
      expect(AppNotification.fromMap('x', {'type': 'something_new', 'userId': 'a'}), isNull);
    });

    test('who cancelled, seen from each side', () {
      final r = reservation(ReservationStatus.cancelled, cancelledBy: 'receiver');
      expect(en.cancelledByText(r, 'bob'), 'You cancelled it');
      expect(en.cancelledByText(r, 'alice'), 'Cancelled by the receiver');
    });

    test('time ago', () {
      expect(en.timeAgo(now.subtract(const Duration(seconds: 20)), now), 'Just now');
      expect(en.timeAgo(now.subtract(const Duration(minutes: 5)), now), '5 min ago');
      expect(en.timeAgo(now.subtract(const Duration(hours: 3)), now), '3 hrs ago');
      expect(ar.timeAgo(now.subtract(const Duration(hours: 2)), now), 'منذ ساعتين');
    });

    test('reservation problems become friendly translated messages', () {
      expect(
        friendlyError(en, const ReservationException(ReservationProblem.taken)),
        'Sorry, someone else reserved this food first.',
      );
      expect(
        friendlyError(en, const ReservationException(ReservationProblem.tooSoon)),
        'Please wait a minute before reserving again.',
      );
      expect(friendlyError(ar, const ReservationException(ReservationProblem.taken)), ar.errorReservationTaken);
    });
  });

  group('timeline', () {
    final en = AppLocalizationsEn();
    List<(String, StepState)> steps(Reservation r) => [for (final s in timelineSteps(r, en)) (s.label, s.state)];

    test('pending -> confirmed -> picked up', () {
      expect(steps(reservation(ReservationStatus.pending)), [
        ('Reserved', StepState.done),
        ('Confirmed', StepState.current),
        ('Picked up', StepState.todo),
      ]);
      expect(steps(reservation(ReservationStatus.completed)).every((s) => s.$2 == StepState.done), isTrue);
    });

    test('cancelled after confirmation shows where it stopped', () {
      expect(steps(reservation(ReservationStatus.cancelled, cancelledBy: 'donor')), [
        ('Reserved', StepState.done),
        ('Confirmed', StepState.done),
        ('Cancelled', StepState.cancelled),
      ]);
    });
  });
}
