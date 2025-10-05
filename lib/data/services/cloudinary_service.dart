import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';

final cloudinaryServiceProvider = Provider<CloudinaryService>((ref) {
  return CloudinaryService();
});

class CloudinaryService {
  /// Uploads any image to Cloudinary and returns the secure URL
  Future<String?> uploadImage(File imageFile) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(AppConstants.cloudinaryApiUrl),
      );

      // Attach preset
      request.fields['upload_preset'] = AppConstants.cloudinaryUploadPreset;

      // Attach file
      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      final response = await request.send();

      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final jsonData = json.decode(responseData);
        return jsonData['secure_url'] as String;
      } else {
        final errorData = await response.stream.bytesToString();
        throw Exception(
            'Cloudinary upload failed: ${response.statusCode}, $errorData');
      }
    } catch (e) {
      throw Exception('Error uploading image: $e');
    }
  }

  /// Upload a profile image for a specific user
  Future<String?> uploadProfileImage(File imageFile, String userId) async {
    try {
      final url = await uploadImage(imageFile);
      return url;
    } catch (e) {
      throw Exception('Profile image upload failed: $e');
    }
  }

  /// Upload a request-related image
  Future<String?> uploadRequestImage(
      File imageFile, String userId, String requestId) async {
    try {
      final url = await uploadImage(imageFile);
      return url;
    } catch (e) {
      throw Exception('Request image upload failed: $e');
    }
  }
}
