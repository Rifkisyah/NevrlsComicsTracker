import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../core/constants/app_constants.dart';
import '../core/utils/error_handler.dart';

class ImageRepository {
  Future<String> uploadImage(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      final response = await http.post(
        Uri.parse(AppConstants.imgbbUploadUrl),
        body: {'key': AppConstants.imgbbApiKey, 'image': base64Image},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data']['url'] as String;
        }
        throw AppException('Failed to upload image');
      } else {
        throw AppException('Failed to upload image: ${response.statusCode}');
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException('Failed to upload image: ${e.toString()}');
    }
  }

  Future<String> uploadImageFromUrl(String imageUrl) async {
    try {
      final response = await http.post(
        Uri.parse(AppConstants.imgbbUploadUrl),
        body: {'key': AppConstants.imgbbApiKey, 'image': imageUrl},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data']['url'] as String;
        }
        throw AppException('Failed to upload image');
      } else {
        throw AppException('Failed to upload image: ${response.statusCode}');
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException('Failed to upload image: ${e.toString()}');
    }
  }

  bool isValidImageUrl(String url) {
    if (url.isEmpty) return false;

    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return false;

    final validExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.webp'];
    final lowercaseUrl = url.toLowerCase();

    return validExtensions.any((ext) => lowercaseUrl.contains(ext)) ||
        url.contains('imgbb.com') ||
        url.contains('i.ibb.co');
  }
}
