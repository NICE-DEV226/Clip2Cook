import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

/// Service for handling file uploads (e.g. avatars)
class UploadService {
  // Use the central API configuration
  static String get baseUrl => ApiConfig.baseUrl;

  Future<String?> uploadAvatar(File imageFile) async {
    try {
      // Get auth token
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      
      if (token == null) {
        throw Exception('No authentication token found');
      }

      // Create multipart request
      final uri = Uri.parse('$baseUrl/users/upload-avatar');
      final request = http.MultipartRequest('POST', uri);
      
      // Add authorization header
      request.headers['Authorization'] = 'Bearer $token';
      
      // Add file
      final fileExtension = imageFile.path.split('.').last.toLowerCase();
      final mimeType = _getMimeType(fileExtension);
      
      request.files.add(
        await http.MultipartFile.fromPath(
          'avatar',
          imageFile.path,
          contentType: MediaType.parse(mimeType),
        ),
      );

      // Send request (with timeout from config)
      final streamedResponse = await request.send().timeout(ApiConfig.defaultTimeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        // Parse JSON response
        final jsonResponse = json.decode(response.body);
        final avatarUrl = jsonResponse['data']?['avatarUrl'] as String?;
        
        if (avatarUrl != null) {
          // Save avatar URL to local storage for persistence
          await prefs.setString('user_avatar_url', avatarUrl);
        }
        
        return avatarUrl;
      } else {
        throw Exception('Upload failed: ${response.statusCode}');
      }
    } catch (e) {
      print('Error uploading avatar: $e');
      return null;
    }
  }

  String _getMimeType(String extension) {
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }
}
