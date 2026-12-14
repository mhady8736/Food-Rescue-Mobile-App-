import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Same limits as the website (lib/uploads.ts): longest side 1600 px, at most 5 MB.
const maxPhotoSide = 1600;
const maxPhotoBytes = 5 * 1024 * 1024;

class PhotoUnreadableException implements Exception {
  const PhotoUnreadableException();
}

class PhotoTooBigException implements Exception {
  const PhotoTooBigException();
}

/// Makes a photo safe and small before it leaves the phone:
/// 1. turns it the right way up (phones often save it sideways plus an "orientation" tag);
/// 2. shrinks it so the longest side is at most [maxPhotoSide];
/// 3. removes ALL metadata: EXIF (GPS location, camera, date), ICC and text chunks;
/// 4. saves it as JPEG, and refuses it if it is still over [maxPhotoBytes].
///
/// Slow for big photos, so the app runs it in the background with [processPhotoInBackground].
Uint8List processPhoto(Uint8List input) {
  final decoded = img.decodeImage(input);
  if (decoded == null) throw const PhotoUnreadableException();

  var image = img.bakeOrientation(decoded);
  final longest = math.max(image.width, image.height);
  if (longest > maxPhotoSide) {
    image = image.width >= image.height
        ? img.copyResize(image, width: maxPhotoSide, interpolation: img.Interpolation.average)
        : img.copyResize(image, height: maxPhotoSide, interpolation: img.Interpolation.average);
  }

  // The privacy part: the encoder writes whatever metadata the image still carries.
  image
    ..exif = img.ExifData()
    ..iccProfile = null
    ..textData = null;

  for (final quality in const [82, 70, 55]) {
    final out = img.encodeJpg(image, quality: quality);
    if (out.length <= maxPhotoBytes) return out;
  }
  throw const PhotoTooBigException();
}

/// Runs [processPhoto] on a background isolate, so the screen doesn't freeze.
Future<Uint8List> processPhotoInBackground(Uint8List input) => compute(processPhoto, input);
