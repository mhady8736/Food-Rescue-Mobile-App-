import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

/// Where the app's Firebase calls go.
///
/// * Debug and profile builds use the **Local Emulator Suite** on this PC (free, safe to break).
/// * Release builds use the **real** Firebase project.
///
/// Photos are the exception: Cloudinary has no emulator, so every build uploads to the real
/// one. (Photos from debug builds are in no real donation, so the cleanup script removes them.)
///
/// Override when needed:
///   flutter run --dart-define=USE_FIREBASE_EMULATORS=false           (debug against real Firebase)
///   flutter run --dart-define=FIREBASE_EMULATOR_HOST=192.168.1.20    (real phone on the same Wi-Fi)
abstract final class FirebaseEnv {
  static const useEmulators = bool.fromEnvironment('USE_FIREBASE_EMULATORS', defaultValue: !kReleaseMode);

  static const _hostOverride = String.fromEnvironment('FIREBASE_EMULATOR_HOST');

  /// The Android emulator reaches the PC at 10.0.2.2. iOS simulator and desktop use localhost.
  static String get emulatorHost {
    if (_hostOverride.isNotEmpty) return _hostOverride;
    return defaultTargetPlatform == TargetPlatform.android ? '10.0.2.2' : 'localhost';
  }

  // Same ports as firebase.json.
  static const authPort = 9099;
  static const firestorePort = 8080;
}

/// Connects the app to Firebase. Called once in main() before runApp().
Future<void> initFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (FirebaseEnv.useEmulators) {
    final host = FirebaseEnv.emulatorHost;
    await FirebaseAuth.instance.useAuthEmulator(host, FirebaseEnv.authPort);
    FirebaseFirestore.instance.useFirestoreEmulator(host, FirebaseEnv.firestorePort);
    // No offline cache with the emulators: emulator data is often reset, and a cache
    // would keep showing documents that no longer exist.
    FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: false);
    debugPrint('[Firebase] using local emulators at $host');
  } else {
    debugPrint('[Firebase] using the real project ${Firebase.app().options.projectId}');
  }
}
