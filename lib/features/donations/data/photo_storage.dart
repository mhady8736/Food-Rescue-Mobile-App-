import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'cloudinary_photo_storage.dart';

/// A photo that is now online: where to show it from, and its id at the photo host.
/// Both are saved in the donation (`imageUrl`, `imagePublicId`).
class UploadedPhoto {
  const UploadedPhoto({required this.url, required this.publicId});

  final String url;
  final String publicId;
}

/// Where donation photos are kept. The rest of the app only knows this interface, so
/// moving to another photo host means writing one new class (and updating the URL check
/// in firestore.rules).
///
/// There is no "delete": deleting at Cloudinary needs the API secret, which must never be
/// in an app. Photos that nothing points to any more are removed by
/// scripts/admin/cleanup-cloudinary.mjs.
abstract interface class PhotoStorage {
  /// Uploads a photo already prepared by `processPhoto` (small, upright, no metadata).
  /// [onProgress] gets 0.0 … 1.0. Throws [PhotoUploadException] if the host refuses it.
  Future<UploadedPhoto> upload(Uint8List bytes, {required void Function(double) onProgress});
}

/// The photo host refused the upload or sent an answer we can't use.
class PhotoUploadException implements Exception {
  const PhotoUploadException(this.details);

  /// For the debug log only, never shown to the user.
  final String details;

  @override
  String toString() => 'PhotoUploadException: $details';
}

/// The only place that chooses Cloudinary. To move to another service, change it here.
final photoStorageProvider = Provider<PhotoStorage>((ref) {
  final storage = CloudinaryPhotoStorage();
  ref.onDispose(storage.close);
  return storage;
});
