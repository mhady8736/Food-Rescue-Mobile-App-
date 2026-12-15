import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'photo_processing.dart';
import 'photo_storage.dart';

/// Donation photos on Cloudinary, with an **unsigned** upload preset.
///
/// Nothing here is secret: the cloud name and the preset name are public by design. The
/// preset (set up in the Cloudinary console) decides the folder and forces a unique name
/// without overwriting. The API secret is only for scripts/admin, never for the app.
class CloudinaryPhotoStorage implements PhotoStorage {
  CloudinaryPhotoStorage({http.Client? client}) : _client = client ?? http.Client();

  static const cloudName = 'hfjoihyp';
  static const uploadPreset = 'food_rescue_unsigned';

  /// Every photo URL starts like this. firestore.rules accepts no other photo URL.
  static const urlPrefix = 'https://res.cloudinary.com/$cloudName/image/upload/';

  static final _endpoint = Uri.https('api.cloudinary.com', '/v1_1/$cloudName/image/upload');
  static const _timeout = Duration(minutes: 2);
  static const _chunk = 16 * 1024;

  final http.Client _client;

  void close() => _client.close();

  @override
  Future<UploadedPhoto> upload(Uint8List bytes, {required void Function(double) onProgress}) async {
    final type = photoTypeOf(bytes);
    if (type == null) throw const PhotoTypeException();
    if (bytes.length > maxPhotoBytes) throw const PhotoTooBigException();

    final form = http.MultipartRequest('POST', _endpoint)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(http.MultipartFile('file', _chunks(bytes, onProgress), bytes.length, filename: 'photo.${type.name}'));
    final response = await _client.send(form).then(http.Response.fromStream).timeout(_timeout);

    if (response.statusCode != 200) {
      throw PhotoUploadException('HTTP ${response.statusCode} ${response.body}');
    }
    final Object? json;
    try {
      json = jsonDecode(response.body);
    } on FormatException {
      throw const PhotoUploadException('the answer is not JSON');
    }
    if (json case {'secure_url': final String url, 'public_id': final String publicId}
        when url.startsWith(urlPrefix) && publicId.isNotEmpty) {
      onProgress(1);
      return UploadedPhoto(url: url, publicId: publicId);
    }
    throw const PhotoUploadException('unexpected answer');
  }

  /// The photo in small pieces, so the progress bar moves as they leave the phone.
  static Stream<List<int>> _chunks(Uint8List bytes, void Function(double) onProgress) async* {
    for (var start = 0; start < bytes.length; start += _chunk) {
      final end = math.min(start + _chunk, bytes.length);
      yield Uint8List.sublistView(bytes, start, end);
      // Kept under 100% until the server has answered.
      onProgress(end / bytes.length * 0.95);
    }
  }
}
