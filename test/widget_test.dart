// Whole screens in English and Arabic, with a fake session in place of Firebase.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_rescue/app.dart';
import 'package:food_rescue/core/firebase/firebase_health.dart';
import 'package:food_rescue/core/storage/shared_preferences_provider.dart';
import 'package:food_rescue/features/admin/application/admin_providers.dart';
import 'package:food_rescue/features/admin/domain/admin_models.dart';
import 'package:food_rescue/features/auth/application/session.dart';
import 'package:food_rescue/features/auth/domain/app_user.dart';
import 'package:food_rescue/features/donations/application/donation_providers.dart';
import 'package:food_rescue/features/donations/domain/donation.dart';
import 'package:food_rescue/features/home/application/dashboard_providers.dart';
import 'package:food_rescue/features/impact/application/impact_providers.dart';
import 'package:food_rescue/features/impact/domain/impact_stats.dart';
import 'package:food_rescue/features/notifications/application/notification_providers.dart';
import 'package:food_rescue/features/reservations/application/reservation_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Starts the app without Firebase: the session is faked.
Future<void> pumpApp(
  WidgetTester tester, {
  Session session = const Session(SessionStage.signedOut),
  Map<String, Object> saved = const {},
  int unread = 0,
  int completed = 0,
  ImpactStats impact = ImpactStats.empty,
  DateTime? verificationSentAt,
}) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sessionProvider.overrideWithValue(session),
        myPrivateProfileProvider.overrideWith((ref) => Stream.value(null)),
        firestoreReachableProvider.overrideWith((ref) async => true),
        myDonationsProvider.overrideWith((ref) => Stream.value(const [])),
        myReservationsProvider.overrideWith((ref) => Stream.value(const [])),
        notificationsProvider.overrideWith((ref) => Stream.value(const [])),
        unreadCountProvider.overrideWith((ref) => Stream.value(unread)),
        completedPickupsProvider.overrideWith((ref) async => completed),
        availableDonationsProvider.overrideWith((ref) async => const []),
        isAdminProvider.overrideWith((ref) async => true),
        adminCountersProvider.overrideWith((ref) async => counters),
        adminUsersProvider.overrideWith((ref) => Stream.value(const [])),
        adminDonationsProvider.overrideWith((ref) => Stream.value(const [])),
        impactProvider.overrideWith((ref) async => impact),
        if (verificationSentAt != null) verificationEmailSentAtProvider.overrideWith(() => _SentAt(verificationSentAt)),
      ],
      child: const FoodRescueApp(),
    ),
  );
  await tester.pumpAndSettle();
}

class _SentAt extends VerificationEmailSentAt {
  _SentAt(this.at);

  final DateTime at;

  @override
  DateTime? build() => at;
}

Session readySession(UserRole role, {int ratingTotal = 0, int ratingCount = 0}) => Session(
  SessionStage.ready,
  user: AppUser(
    uid: 'u1',
    name: 'Mona',
    role: role,
    status: UserStatus.active,
    ratingTotal: ratingTotal,
    ratingCount: ratingCount,
  ),
);

const counters = AdminCounters(
  users: {UserRole.donor: 3, UserRole.receiver: 5, UserRole.admin: 1},
  donations: {DonationStatus.available: 4, DonationStatus.removed: 1},
  reservations: {},
);

void main() {
  group('logged out', () {
    testWidgets('opens the welcome page in English, left to right', (tester) async {
      await pumpApp(tester);

      expect(find.text('Rescue food. Feed people.'), findsOneWidget);
      expect(find.text('Join now'), findsWidgets);
      expect(Directionality.of(tester.element(find.text('Join now').first)), TextDirection.ltr);
    });

    testWidgets('switching to Arabic flips to right to left and is saved', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.text('عربي'));
      await tester.pumpAndSettle();

      expect(find.text('انضم الآن'), findsWidgets);
      expect(Directionality.of(tester.element(find.text('انضم الآن').first)), TextDirection.rtl);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_locale'), 'ar');
    });

    testWidgets('opens in the saved language', (tester) async {
      await pumpApp(tester, saved: {'app_locale': 'ar'});

      expect(find.text('أنقذ الطعام. أطعم الناس.'), findsOneWidget);
    });

    testWidgets('Log in and Join now open their pages', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);

      await tester.tap(find.text('Join now').first);
      await tester.pumpAndSettle();
      expect(find.text('Create your account'), findsOneWidget);
    });

    testWidgets('the register form checks the fields before sending anything', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Join now').first);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Create account'));
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();

      expect(find.text('Choose donor or receiver.'), findsOneWidget);
      expect(find.text('Name is required.'), findsOneWidget);
      expect(find.text('Email is required.'), findsOneWidget);
      expect(find.text('Password is required.'), findsOneWidget);
    });
  });

  group('main app', () {
    testWidgets('a donor gets the donor tabs', (tester) async {
      await pumpApp(tester, session: readySession(UserRole.donor));

      expect(find.text('Hello, Mona'), findsOneWidget);
      expect(find.text('My donations'), findsWidgets);
      expect(find.text('Browse'), findsNothing);

      await tester.tap(find.byIcon(Icons.inventory_2_outlined).last);
      await tester.pumpAndSettle();
      expect(find.text("You haven't posted any donations yet"), findsOneWidget);
      expect(find.text('Post your first donation'), findsOneWidget);

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Hello, Mona'), findsOneWidget);
    });

    testWidgets('a new donor sees the dashboard numbers and a first step', (tester) async {
      await pumpApp(tester, session: readySession(UserRole.donor, ratingTotal: 9, ratingCount: 2), completed: 7);

      expect(find.text('Active donations'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('4.5'), findsOneWidget);
      expect(find.text('Based on 2 reviews'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Post your first donation'), 200);
      expect(find.text('Post your first donation'), findsOneWidget);
      expect(find.text('Add a donation'), findsWidgets);
    });

    testWidgets('a receiver dashboard shows empty states with a next step', (tester) async {
      await pumpApp(tester, session: readySession(UserRole.receiver));

      expect(find.text('Active reservations'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('No active reservations'), 200);
      expect(find.text('No active reservations'), findsOneWidget);
      expect(find.text('Browse food'), findsOneWidget);
    });

    testWidgets('an admin gets the admin tabs and counters', (tester) async {
      await pumpApp(tester, session: readySession(UserRole.admin));

      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('Users'), findsWidgets);
      expect(find.text('Browse'), findsNothing);
      expect(find.text('9'), findsOneWidget); // all users
      expect(find.text('5'), findsWidgets); // receivers, and all donations

      await tester.tap(find.byIcon(Icons.group_outlined).last);
      await tester.pumpAndSettle();
      expect(find.text('No users found'), findsOneWidget);
    });

    testWidgets('a receiver gets the receiver tabs', (tester) async {
      await pumpApp(tester, session: readySession(UserRole.receiver));

      expect(find.text('Browse'), findsOneWidget);
      expect(find.text('My donations'), findsNothing);
    });

    testWidgets('the Notifications tab shows a live unread badge', (tester) async {
      await pumpApp(tester, session: readySession(UserRole.donor), unread: 3);

      expect(find.descendant(of: find.byType(Badge), matching: find.text('3')), findsOneWidget);
    });

    testWidgets('no badge when everything is read', (tester) async {
      await pumpApp(tester, session: readySession(UserRole.donor));

      expect(find.byType(Badge), findsNothing);
    });

    testWidgets('Reservations: Active and Past tabs with empty states', (tester) async {
      await pumpApp(tester, session: readySession(UserRole.receiver));

      await tester.tap(find.text('Reservations').last);
      await tester.pumpAndSettle();
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('No active reservations'), findsOneWidget);
      expect(find.text('Browse food'), findsWidgets);

      await tester.tap(find.text('Past'));
      await tester.pumpAndSettle();
      expect(find.text('No past reservations yet'), findsOneWidget);
    });

    testWidgets('the profile tab has the language switch and Log out', (tester) async {
      await pumpApp(tester, session: readySession(UserRole.receiver));

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      expect(find.text('Your profile'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Edit profile'), 200);
      expect(find.text('Edit profile'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('عربي'), 200);
      expect(find.text('عربي'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Log out'), 200);
      expect(find.text('Log out'), findsOneWidget);
    });
  });

  group('impact', () {
    final stats = ImpactStats.fromMap({
      'completedPickups': 12,
      'rescued': {
        'kg': {'quantity': 7.5, 'pickups': 2},
      },
      'byFoodType': {'bakery': 4, 'dairy': 2},
      'byDay': {'${dayNumber(DateTime.now())}': 3},
      'donors': 3,
      'receivers': 5,
    });

    testWidgets('the welcome page shows real numbers and opens the Impact page logged out', (tester) async {
      await pumpApp(tester, impact: stats);

      expect(find.text('12'), findsOneWidget);
      await tester.tap(find.text('Completed pickups'));
      await tester.pumpAndSettle();

      expect(find.text('Our impact'), findsOneWidget);
      expect(find.text('7.5 kg'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Bakery & bread is shared the most: 4 of 6 donations.'), 300);
      expect(find.text('Bakery & bread is shared the most: 4 of 6 donations.'), findsOneWidget);
      await tester.scrollUntilVisible(find.textContaining('3 pickups in the last 30 days'), 300);
    });

    testWidgets('empty impact says so instead of showing empty charts', (tester) async {
      await pumpApp(tester, session: readySession(UserRole.receiver));
      await tester.scrollUntilVisible(find.text('See our impact'), 300);
      await tester.tap(find.text('See our impact'));
      await tester.pumpAndSettle();

      expect(find.text('No completed pickups yet.'), findsOneWidget);
      expect(find.text('No donations shared yet.'), findsOneWidget);
    });
  });

  testWidgets('verify email: the resend button works again after the countdown', (tester) async {
    await pumpApp(
      tester,
      session: const Session(
        SessionStage.unverified,
        user: AppUser(uid: 'u1', name: 'Mona', role: UserRole.donor, status: UserStatus.active),
      ),
      verificationSentAt: DateTime.now().subtract(const Duration(seconds: 58)),
    );
    OutlinedButton resend() => tester.widget(find.widgetWithText(OutlinedButton, 'Resend link'));

    expect(find.textContaining('Resend link in'), findsOneWidget);
    // The countdown reads the real clock, the redraw timer runs on the test's clock.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2500)));
    await tester.pump(const Duration(seconds: 1));
    expect(resend().onPressed, isNotNull);
  });

  testWidgets('a suspended account only sees the suspended page', (tester) async {
    await pumpApp(
      tester,
      session: const Session(
        SessionStage.suspended,
        user: AppUser(uid: 'u1', name: 'Mona', role: UserRole.donor, status: UserStatus.suspended),
      ),
    );

    expect(find.text('Your account is suspended'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
