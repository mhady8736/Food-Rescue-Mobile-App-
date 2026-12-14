import 'package:flutter_test/flutter_test.dart';
import 'package:food_rescue/core/errors/error_messages.dart';
import 'package:food_rescue/core/errors/offline_exception.dart';
import 'package:food_rescue/core/l10n/generated/app_localizations_ar.dart';
import 'package:food_rescue/core/l10n/generated/app_localizations_en.dart';
import 'package:food_rescue/features/auth/data/user_repository.dart';

// Step 4 fix: without internet Firestore says "missing" from its cache. That must
// show "no connection, try again", never the "complete your profile" page.
void main() {
  final profile = {'name': 'Mona', 'role': 'donor', 'status': 'active', 'ratingTotal': 0, 'ratingCount': 0};

  test('a profile from the server is read normally', () {
    final user = userFromSnapshot('u1', exists: true, fromCache: false, data: profile);
    expect(user?.name, 'Mona');
  });

  test('a profile from the cache (offline) is still used', () {
    final user = userFromSnapshot('u1', exists: true, fromCache: true, data: profile);
    expect(user?.name, 'Mona');
  });

  test('missing on the SERVER = really no profile yet (complete profile)', () {
    expect(userFromSnapshot('u1', exists: false, fromCache: false), isNull);
  });

  test('missing only in the CACHE = offline, not "no profile"', () {
    expect(() => userFromSnapshot('u1', exists: false, fromCache: true), throwsA(isA<OfflineException>()));
  });

  test('the offline error becomes the translated "no internet" message', () {
    expect(friendlyError(AppLocalizationsEn(), const OfflineException()), AppLocalizationsEn().errorNoInternet);
    expect(friendlyError(AppLocalizationsAr(), const OfflineException()), AppLocalizationsAr().errorNoInternet);
  });
}
