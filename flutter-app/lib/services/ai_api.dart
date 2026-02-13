import 'dart:convert';
import 'dart:io';
import 'api_service.dart';
import 'api_config.dart';

/// AI API service for Clip2Cook video analysis
/// Calls the backend's video endpoints.
class AiApi {
  // Routes now match video.routes.js (prefixed by /api/v1 in ApiService)
  
  /// Analyze video by URL — main use case
  /// Matches POST /api/v1/analyze-video
  static Future<Map<String, dynamic>> analyzeVideo({
    required String authToken,
    String? videoUrl,
    String? platform,
    String? language = 'en',
    String? appVersion,
  }) async {
    final body = {
      'video_url': videoUrl,
      'language': language,
      'deviceInfo': {
        'platform': platform ?? (Platform.isIOS ? 'ios' : 'android'),
        'appVersion': appVersion ?? '1.0.0',
        'deviceModel': Platform.operatingSystem,
      },
    };
    
    // URL-based analysis (standard path)
    final response = await ApiService.post(
      '/analyze-video',
      body: body,
      authToken: authToken,
      customTimeout: ApiConfig.analysisTimeout,
    );
    
    return jsonDecode(response.body);
  }
  
  /// Get supported platforms (Mocked for now as backend doesn't have it)
  static Future<List<Map<String, dynamic>>> getSupportedPlatforms() async {
    return [
      {'id': 'youtube', 'name': 'YouTube'},
      {'id': 'tiktok', 'name': 'TikTok'},
    ];
  }
}
