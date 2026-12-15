// Form checks (same limits as the website and firestore.rules).

import 'package:flutter_test/flutter_test.dart';
import 'package:food_rescue/core/l10n/generated/app_localizations_en.dart';
import 'package:food_rescue/core/validation/validators.dart';

void main() {
  final v = Validators(AppLocalizationsEn());

  test('name: 2 to 100 characters', () {
    expect(v.name(''), 'Name is required.');
    expect(v.name(' a '), 'Name must be at least 2 characters.');
    expect(v.name('x' * 101), 'Name is too long.');
    expect(v.name('Mona'), isNull);
  });

  test('email', () {
    expect(v.email(''), 'Email is required.');
    expect(v.email('mona@'), 'Enter a valid email address.');
    expect(v.email(' mona@example.com '), isNull);
  });

  test('new password: at least 8 characters', () {
    expect(v.newPassword(''), 'Password is required.');
    expect(v.newPassword('1234567'), 'Password must be at least 8 characters.');
    expect(v.newPassword('12345678'), isNull);
  });

  test('phone: optional, digits, at most 30', () {
    expect(v.phone(''), isNull);
    expect(v.phone('+20 100 123 4567'), isNull);
    expect(v.phone('call me'), 'Use digits only (you can start with +).');
    expect(v.phone('1' * 31), 'Phone is too long.');
  });
}
