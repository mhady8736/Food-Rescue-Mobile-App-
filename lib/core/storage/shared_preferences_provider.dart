import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The phone's small key/value storage.
///
/// It is opened once in main() before the app starts, then handed to Riverpod
/// with `overrideWithValue`, so any provider can read it without waiting.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider is overridden in main()'),
);
