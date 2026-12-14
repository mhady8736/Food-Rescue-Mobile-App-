import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Uploads and deletes donation photos in Cloud Storage.
///
/// Path: `donations/{donorUid}/{donationId}/photo_{millis}.jpg`.
/// * The uid in the path is how storage.rules knows who owns the file.
/// * A new name for every upload: the old and the new photo never overwrite each
///   other, so replacing a photo is "upload new → save the document → delete old".
class PhotoStorage {
  PhotoStorage(this._storage);

  final FirebaseStorage _storage;

  static String pathFor(String donorUid, String donationId, DateTime now) =>
      'donations/$donorUid/$donationId/photo_${now.millisecondsSinceEpoch}.jpg';

  /// Uploads [jpeg] and returns its download URL. [onProgress] gets 0.0 … 1.0.
  Future<String> upload(
    String path,
    Uint8List jpeg, {
    required ValueChanged<double> onProgress,
  }) async {
    final ref = _storage.ref(path);
    final task = ref.putData(jpeg, SettableMetadata(contentType: 'image/jpeg'));
    final sub = task.snapshotEvents.listen((s) {
      if (s.totalBytes > 0) onProgress(s.bytesTransferred / s.totalBytes);
    });
    try {
      await task.timeout(const Duration(minutes: 2));
      onProgress(1);
      return await ref.getDownloadURL();
    } finally {
      await sub.cancel();
    }
  }

  /// Deletes a photo. Never throws: a leftover file is not worth an error message
  /// (the donation itself is already saved or deleted at this point).
  Future<void> deleteQuietly(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      await _storage.ref(path).delete().timeout(const Duration(seconds: 15));
    } catch (e) {
      debugPrint('[PhotoStorage] could not delete $path: $e');
    }
  }
}

final firebaseStorageProvider = Provider<FirebaseStorage>((ref) => FirebaseStorage.instance);

final photoStorageProvider = Provider<PhotoStorage>(
  (ref) => PhotoStorage(ref.watch(firebaseStorageProvider)),
);
