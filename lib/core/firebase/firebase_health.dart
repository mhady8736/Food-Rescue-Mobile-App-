import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Development check: can the app reach Firestore (the emulator in debug builds)?
///
/// It asks the server for a document. The rules have no block for `_health`, so the
/// answer is "permission-denied". That is good news: the server is there and answered.
final firestoreReachableProvider = FutureProvider<bool>((ref) async {
  try {
    await FirebaseFirestore.instance
        .doc('_health/ping')
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 8));
    return true;
  } on FirebaseException catch (e) {
    return e.code == 'permission-denied';
  } on TimeoutException {
    return false;
  }
});
