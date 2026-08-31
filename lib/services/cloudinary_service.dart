import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

/// Unsigned Cloudinary upload (safe for client apps — no API secret).
///
/// Setup (required once):
/// 1. https://console.cloudinary.com → copy **Cloud name**
/// 2. Settings → Upload → **Add upload preset**
///    - Signing mode: **Unsigned**  (not Signed)
///    - Save → copy the **Preset name**
/// 3. Paste both values below in defaultValue
class CloudinaryService {
  // ── PUT YOUR REAL VALUES HERE ─────────────────────────────────────────
  static const String cloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
    defaultValue: 'dnfkmn92c', // e.g. 'dxxxxx'
  );
  static const String uploadPreset = String.fromEnvironment(
    'CLOUDINARY_UPLOAD_PRESET',
    defaultValue: 'oqydqzto', // e.g. 'birtakhabar_unsigned'
  );
  // ─────────────────────────────────────────────────────────────────────
 
  // Validates *shape*, not a specific placeholder string — checking against
  // a literal sentinel value breaks the moment that value becomes your real
  // config (as happened here: cloudName's placeholder and its real value
  // were made identical, so the old check was permanently false).
  static bool get isConfigured =>
      cloudName.isNotEmpty &&
      uploadPreset.isNotEmpty &&
      !cloudName.contains(' ') &&
      !uploadPreset.contains(' ') &&
      cloudName.toUpperCase() != 'YOUR_CLOUD_NAME' &&
      uploadPreset.toUpperCase() != 'YOUR_UNSIGNED_PRESET';
 
  /// Upload an [XFile] from image_picker (mobile + web).
  /// Returns the HTTPS `secure_url`.
  static Future<String?> uploadImage(
    XFile file, {
    String? folder,
  }) async {
    if (!isConfigured) {
      throw Exception(
        'Cloudinary not configured.\n'
        'Open lib/services/cloudinary_service.dart and set cloudName + uploadPreset.\n'
        'Preset must be Unsigned in Cloudinary Console.',
      );
    }
 
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );
 
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = uploadPreset;
 
    // Only send folder if preset allows it (optional)
    if (folder != null && folder.isNotEmpty) {
      request.fields['folder'] = folder;
    }
 
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      throw Exception('Selected image is empty');
    }
 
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
 
    final streamed = await request.send().timeout(
      const Duration(seconds: 60),
    );
    final body = await streamed.stream.bytesToString();
 
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      debugPrint('Cloudinary error ${streamed.statusCode}: $body');
      String detail = body;
      try {
        final err = jsonDecode(body) as Map<String, dynamic>;
        detail = (err['error'] is Map)
            ? (err['error']['message']?.toString() ?? body)
            : (err['error']?.toString() ?? body);
      } catch (_) {}
      throw Exception(
        'Image upload failed (${streamed.statusCode}): $detail\n'
        'Check: cloud name="$cloudName", preset="$uploadPreset" is Unsigned.',
      );
    }
 
    final json = jsonDecode(body) as Map<String, dynamic>;
    final url = json['secure_url'] as String?;
    if (url == null || url.isEmpty) {
      throw Exception('Cloudinary response missing secure_url');
    }
    return url;
  }
}
 