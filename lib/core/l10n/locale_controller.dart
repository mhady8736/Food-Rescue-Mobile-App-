import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../storage/shared_preferences_provider.dart';

/// The languages the app speaks. English comes first: it is the fallback.
const supportedAppLocales = [Locale('en'), Locale('ar')];

const _storageKey = 'app_locale';

/// Remembers the language the user picked.
///
/// The state is `null` until the user picks one: then the app follows the phone's language.
class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    final code = ref.watch(sharedPreferencesProvider).getString(_storageKey);
    return code == null ? null : Locale(code);
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    await ref.read(sharedPreferencesProvider).setString(_storageKey, locale.languageCode);
  }
}

/// The chosen app language (null = follow the phone).
final localeControllerProvider = NotifierProvider<LocaleController, Locale?>(LocaleController.new);

/// Picks the app language from the phone's preferred languages, in order:
/// the first one we support wins, otherwise English.
Locale resolveAppLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  for (final locale in preferred ?? const <Locale>[]) {
    for (final candidate in supported) {
      if (candidate.languageCode == locale.languageCode) return candidate;
    }
  }
  return supportedAppLocales.first;
}
