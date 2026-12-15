// Photo upload with a fake server: nothing is really sent to Cloudinary.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:food_rescue/features/donations/data/cloudinary_photo_storage.dart';
import 'package:food_rescue/features/donations/data/photo_processing.dart';
import 'package:food_rescue/features/donations/data/photo_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Uint8List jpeg([int size = 100000]) => Uint8List(size)..setAll(0, const [0xFF, 0xD8, 0xFF, 0xE0]);

const goodUrl = 'https://res.cloudinary.com/hfjoihyp/image/upload/v1/abc.jpg';

CloudinaryPhotoStorage answering(int status, Object body, [void Function(http.Request)? onRequest]) =>
    CloudinaryPhotoStorage(
      client: MockClient((request) async {
        onRequest?.call(request);
        return http.Response(body is String ? body : jsonEncode(body), status);
      }),
    );

void main() {
  test('uploads unsigned to our cloud and returns the https link and the public id', () async {
    late http.Request sent;
    final progress = <double>[];
    final storage = answering(200, {'secure_url': goodUrl, 'public_id': 'abc'}, (r) => sent = r);

    final photo = await storage.upload(jpeg(), onProgress: progress.add);

    expect((photo.url, photo.publicId), (goodUrl, 'abc'));
    expect(sent.url.toString(), 'https://api.cloudinary.com/v1_1/hfjoihyp/image/upload');
    final body = latin1.decode(sent.bodyBytes);
    expect(body, contains('food_rescue_unsigned'));
    expect(body, contains('filename="photo.jpg"'));
    // Nothing secret leaves the app.
    expect(body, isNot(contains('api_key')));
    expect(body, isNot(contains('signature')));
    expect(sent.bodyBytes.length, greaterThan(100000));
    expect(progress, [...progress]..sort());
    expect(progress.last, 1);
  });

  test('an answer with a link outside our cloud is refused', () {
    final storage = answering(200, {'secure_url': 'https://evil.example/abc.jpg', 'public_id': 'abc'});
    expect(storage.upload(jpeg(), onProgress: (_) {}), throwsA(isA<PhotoUploadException>()));
  });

  test('errors from Cloudinary become PhotoUploadException', () {
    for (final storage in [
      answering(400, {
        'error': {'message': 'Upload preset not found'},
      }),
      answering(200, '<html>not json</html>'),
      answering(200, {'public_id': 'abc'}),
    ]) {
      expect(storage.upload(jpeg(), onProgress: (_) {}), throwsA(isA<PhotoUploadException>()));
    }
  });

  test('a file that is too big or not a photo never leaves the phone', () async {
    var calls = 0;
    final storage = answering(200, '', (_) => calls++);
    await expectLater(
      storage.upload(jpeg(maxPhotoBytes + 1), onProgress: (_) {}),
      throwsA(isA<PhotoTooBigException>()),
    );
    await expectLater(storage.upload(Uint8List(50), onProgress: (_) {}), throwsA(isA<PhotoTypeException>()));
    expect(calls, 0);
  });
}
