import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Same limits as the website (lib/uploads.ts): longest side 1600 px, at most 5 MB.
const maxPhotoSide = 1600;
const maxPhotoBytes = 5 * 1024 * 1024;

/// The file is not an image we can open.
class PhotoUnreadableException implements Exception {
  const PhotoUnreadableException();
}

/// Still over the size limit after we made it smaller.
class PhotoTooBigException implements Exception {
  const PhotoTooBigException();
}

/// Not a JPG, PNG or WEBP.
class PhotoTypeException implements Exception {
  const PhotoTypeException();
}

/// The only photo types the app takes.
enum PhotoType { jpg, png, webp }

/// The real type, read from the first bytes: a file name can lie. Null for anything else.
PhotoType? photoTypeOf(Uint8List b) {
  bool has(int at, List<int> bytes) =>
      b.length >= at + bytes.length && Iterable<int>.generate(bytes.length).every((i) => b[at + i] == bytes[i]);
  if (has(0, const [0xFF, 0xD8, 0xFF])) return PhotoType.jpg;
  if (has(0, const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) return PhotoType.png;
  if (has(0, 'RIFF'.codeUnits) && has(8, 'WEBP'.codeUnits)) return PhotoType.webp;
  return null;
}

/// Makes a photo (JPG, PNG or WEBP) safe and small before it leaves the phone:
/// 1. turns it the right way up (phones often save it sideways plus an "orientation" tag);
/// 2. shrinks it so the longest side is at most [maxPhotoSide];
/// 3. removes ALL metadata: EXIF (GPS location, camera, date), ICC and text chunks;
/// 4. saves it as JPEG, and refuses it if it is still over [maxPhotoBytes].
///
/// Slow for big photos, so the app runs it in the background with [processPhotoInBackground].
Uint8List processPhoto(Uint8List input) {
  if (photoTypeOf(input) == null) throw const PhotoTypeException();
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
