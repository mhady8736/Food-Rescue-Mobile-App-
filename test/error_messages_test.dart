// Every error must become a clear sentence, never a technical code.

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_rescue/core/errors/error_messages.dart';
import 'package:food_rescue/core/l10n/generated/app_localizations_ar.dart';
import 'package:food_rescue/core/l10n/generated/app_localizations_en.dart';

void main() {
  final en = AppLocalizationsEn();

  FirebaseAuthException auth(String code, [String? message]) => FirebaseAuthException(code: code, message: message);

  test('wrong password (old and new Firebase codes)', () {
    expect(friendlyError(en, auth('wrong-password')), en.errorInvalidCredentials);
    expect(friendlyError(en, auth('invalid-credential')), en.errorInvalidCredentials);
  });

  test('email already used, weak password', () {
    expect(friendlyError(en, auth('email-already-in-use')), en.errorEmailTaken);
    expect(friendlyError(en, auth('weak-password')), en.errorWeakPassword);
  });

  test('no internet, including the "unknown + failed to connect" Android case', () {
    expect(friendlyError(en, auth('network-request-failed')), en.errorNoInternet);
    expect(
      friendlyError(en, auth('unknown', 'An internal error has occurred. [ Failed to connect to /10.0.2.2:9099 ]')),
      en.errorNoInternet,
    );
    expect(friendlyError(en, TimeoutException('write')), en.errorNoInternet);
  });

  test('anything else gets the general message, translated', () {
    expect(friendlyError(en, auth('unknown', 'boom')), en.errorGeneric);
    expect(friendlyError(AppLocalizationsAr(), StateError('x')), 'حدث خطأ ما. حاول مرة أخرى.');
  });
}
