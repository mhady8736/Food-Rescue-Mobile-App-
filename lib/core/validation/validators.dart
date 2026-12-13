import '../l10n/l10n.dart';

/// Form checks. Same limits as the website and `firestore.rules`.
/// Each returns a translated message, or null when the value is fine.
class Validators {
  const Validators(this.l10n);

  final AppLocalizations l10n;

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final _phone = RegExp(r'^\+?[0-9 ()-]*$');

  String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return l10n.nameRequired;
    if (v.length < 2) return l10n.nameMin;
    if (v.length > 100) return l10n.nameMax;
    return null;
  }

  String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return l10n.emailRequired;
    if (!_email.hasMatch(v)) return l10n.emailInvalid;
    return null;
  }

  /// For log in: only "not empty" (the server decides if it's right).
  String? passwordPresent(String? value) =>
      (value == null || value.isEmpty) ? l10n.passwordRequired : null;

  /// For sign up: 8 to 128 characters.
  String? newPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return l10n.passwordRequired;
    if (v.length < 8) return l10n.passwordMin;
    if (v.length > 128) return l10n.passwordMax;
    return null;
  }

  /// Optional: empty is fine.
  String? phone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    if (v.length > 30) return l10n.phoneMax;
    if (!_phone.hasMatch(v)) return l10n.phoneInvalid;
    return null;
  }
}
