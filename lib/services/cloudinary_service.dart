import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

/// Unsigned Cloudinary upload (safe for client apps).
///
/// Setup:
/// 1. Cloudinary Console → Settings → Upload → Add upload preset
/// 2. Signing mode: **Unsigned**
/// 3. Folder (optional): `birtakhabar/tips`
/// 4. Put cloud name + preset name below (or use --dart-define)
class CloudinaryService {
  // ── Replace with your values ──────────────────────────────────────────
  static const String cloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
    defaultValue: 'dnfkmn92c',
  );
  static const String uploadPreset = String.fromEnvironment(
    'CLOUDINARY_UPLOAD_PRESET',
    defaultValue: 'birtakhabar/tips',
  );
  // ─────────────────────────────────────────────────────────────────────

  static bool get isConfigured =>
      cloudName != 'YOUR_CLOUD_NAME' &&
      uploadPreset != 'YOUR_UNSIGNED_PRESET' &&
      cloudName.isNotEmpty &&
      uploadPreset.isNotEmpty;

  /// Upload an [XFile] from image_picker. Works on mobile and web.
  /// Returns the secure HTTPS URL, or null if no file / not configured.
  static Future<String?> uploadImage(
    XFile file, {
    String folder = 'birtakhabar/tips',
  }) async {
    if (!isConfigured) {
      throw Exception(
        'Cloudinary not configured. Set cloudName and uploadPreset in '
        'lib/services/cloudinary_service.dart (or use --dart-define).',
      );
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = uploadPreset
      ..fields['folder'] = folder;

    final bytes = await file.readAsBytes();
    final filename = file.name.isNotEmpty
        ? file.name
        : 'tip_${DateTime.now().millisecondsSinceEpoch}.jpg';

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: filename,
      ),
    );

    final streamed = await request.send();
    final body = await streamed.stream.bytesToString();

    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      debugPrint('Cloudinary error ${streamed.statusCode}: $body');
      throw Exception('Image upload failed (${streamed.statusCode})');
    }

    final json = jsonDecode(body) as Map<String, dynamic>;
    final url = json['secure_url'] as String?;
    if (url == null || url.isEmpty) {
      throw Exception('Cloudinary response missing secure_url');
    }
    return url;
  }
}