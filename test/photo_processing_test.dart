// Photos are made smaller before upload and lose their GPS data (privacy).

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:food_rescue/features/donations/data/photo_processing.dart';
import 'package:image/image.dart' as img;

/// A JPEG like a phone camera makes: big, with GPS and camera details in its EXIF.
Uint8List cameraJpeg({int width = 3000, int height = 2000, int orientation = 1}) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(200, 120, 40));
  image.exif.imageIfd['Make'] = 'TestPhone';
  image.exif.imageIfd.orientation = orientation;
  image.exif.gpsIfd.gpsLatitude = 30.0444;
  image.exif.gpsIfd.gpsLatitudeRef = 'N';
  image.exif.gpsIfd.gpsLongitude = 31.2357;
  image.exif.gpsIfd.gpsLongitudeRef = 'E';
  return img.encodeJpg(image);
}

void main() {
  test('the test photo really carries GPS data (so the next test means something)', () {
    final decoded = img.decodeJpg(cameraJpeg())!;
    expect(decoded.exif.gpsIfd.gpsLatitude, closeTo(30.0444, 0.001));
  });

  test('removes all EXIF (GPS included) and shrinks to 1600 px', () {
    final out = processPhoto(cameraJpeg());
    final decoded = img.decodeJpg(out)!;

    expect(decoded.width, 1600);
    expect(decoded.height, 1067);
    expect(decoded.exif.isEmpty, isTrue);
    expect(decoded.exif.gpsIfd.hasGPSLatitude, isFalse);
    // No "Exif" block anywhere in the file.
    expect(String.fromCharCodes(out).contains('Exif'), isFalse);
    expect(out.length, lessThanOrEqualTo(maxPhotoBytes));
  });

  test('a sideways phone photo is turned upright before the tag is removed', () {
    // Orientation 6 = "rotate 90° to display": a 3000x2000 file shown as 2000x3000.
    final decoded = img.decodeJpg(processPhoto(cameraJpeg(orientation: 6)))!;
    expect(decoded.width, 1067);
    expect(decoded.height, 1600);
  });

  test('small photos keep their size', () {
    final decoded = img.decodeJpg(processPhoto(cameraJpeg(width: 800, height: 600)))!;
    expect((decoded.width, decoded.height), (800, 600));
  });

  test('a file that is not a photo is refused', () {
    expect(() => processPhoto(Uint8List.fromList(List.filled(100, 7))), throwsA(isA<PhotoTypeException>()));
  });

  test('a damaged JPG is refused', () {
    expect(() => processPhoto(Uint8List.fromList([0xFF, 0xD8, 0xFF, ...List.filled(100, 7)])), throwsA(anything));
  });

  test('JPG, PNG and WEBP only: a GIF or BMP is refused', () {
    final image = img.Image(width: 8, height: 8);
    expect(img.decodeJpg(processPhoto(img.encodePng(image))), isNotNull);
    expect(() => processPhoto(img.encodeGif(image)), throwsA(isA<PhotoTypeException>()));
    expect(() => processPhoto(img.encodeBmp(image)), throwsA(isA<PhotoTypeException>()));
  });
}
