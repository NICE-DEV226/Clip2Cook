import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../data/models/recipe_model.dart';
import 'api_config.dart';
import 'api_service.dart';

/// Clip2Cook Backend API Service
/// High-level API wrapper for the Clip2Cook backend.
class Clip2CookApi {
  static String get baseUrl => ApiConfig.baseUrl;
  
  // Headers are now managed by ApiService or explicitly passed
  
  /// Analyser une vidéo et obtenir une recette
  static Future<AnalysisResult> analyzeVideo({
    required String videoUrl,
    required String language,
    String? platform,
    String? appVersion,
    String? authToken,
  }) async {
    final body = {
      'video_url': videoUrl,
      'language': language,
      if (authToken == null) 'userId': 'anonymous_user_${Platform.operatingSystem}',
      'deviceInfo': {
        'platform': Platform.isIOS ? 'ios' : 'android',
        'appVersion': appVersion ?? '1.0.0',
        'deviceModel': Platform.operatingSystem,
      },
    };

    print('Clip2CookApi: Sending body: $body');

    try {
      final response = await ApiService.post(
        '/analyze-video',
        body: body,
        authToken: authToken,
        customTimeout: ApiConfig.analysisTimeout,
      );

      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return AnalysisResult.fromJson(data);
      } else {
        throw ApiException(data['error']?['message'] ?? 'Analysis failed');
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('An unexpected error occurred: $e');
    }
  }

  /// Télécharger et analyser une vidéo locale
  static Future<AnalysisResult> uploadVideo({
    required String filePath,
    required String language,
    String? authToken,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/upload?language=$language');
      final request = http.MultipartRequest('POST', uri);
      
      if (authToken != null) {
        request.headers['Authorization'] = 'Bearer $authToken';
      }
      request.headers['x-api-key'] = ApiConfig.apiKey;

      final file = await http.MultipartFile.fromPath(
        'video',
        filePath,
        contentType: MediaType('video', 'mp4'),
      );
      request.files.add(file);

      final streamedResponse = await request.send().timeout(ApiConfig.analysisTimeout);
      final response = await http.Response.fromStream(streamedResponse);

      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return AnalysisResult.fromJson(data);
      } else {
        throw ApiException(data['error']?['message'] ?? 'Upload failed');
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Upload error: $e');
    }
  }

  /// Obtenir les informations de quota utilisateur
  static Future<QuotaInfo> getUserQuota(String? authToken) async {
    try {
      final response = await ApiService.get(
        '/user/quota',
        authToken: authToken,
      );

      final data = jsonDecode(response.body);
      return QuotaInfo.fromJson(data['data']);
    } catch (e) {
      throw ApiException('Failed to get quota: $e');
    }
  }

  /// Obtenir les analytics utilisateur
  static Future<UserAnalytics> getUserAnalytics(String? authToken) async {
    try {
      final response = await ApiService.get(
        '/user/analytics',
        authToken: authToken,
      );

      final data = jsonDecode(response.body);
      return UserAnalytics.fromJson(data['data']);
    } catch (e) {
      throw ApiException('Failed to get analytics: $e');
    }
  }

  /// Obtenir la configuration publique
  static Future<AppConfig> getPublicConfig() async {
    try {
      final response = await ApiService.get('/config/public');
      final data = jsonDecode(response.body);
      return AppConfig.fromJson(data['data']);
    } catch (e) {
      throw ApiException('Failed to get config: $e');
    }
  }

  /// Vérifier la version de l'app
  static Future<VersionCheck> checkAppVersion(String currentVersion) async {
    try {
      final response = await ApiService.get(
        '/version/check',
        // Pass version in headers as backend expects
      );

      final data = jsonDecode(response.body);
      return VersionCheck.fromJson(data['data']);
    } catch (e) {
      throw ApiException('Failed to check version: $e');
    }
  }

  /// Envoyer un feedback
  static Future<void> sendFeedback({
    required String type,
    required String message,
    int? rating,
    String? recipeId,
    String? authToken,
  }) async {
    final body = {
      'type': type,
      'message': message,
      if (rating != null) 'rating': rating,
      if (recipeId != null) 'recipe_id': recipeId,
      'device_info': {
        'platform': Platform.operatingSystem,
        'app_version': '1.0.0',
        'os_version': Platform.operatingSystemVersion,
      },
    };

    try {
      await ApiService.post(
        '/feedback',
        body: body,
        authToken: authToken,
      );
    } catch (e) {
      throw ApiException('Failed to send feedback: $e');
    }
  }

  /// Obtenir les catégories de recettes
  static Future<List<String>> getRecipeCategories() async {
    try {
      final response = await ApiService.get('/recipes/categories');
      final data = jsonDecode(response.body);
      return List<String>.from(data['data']);
    } catch (e) {
      throw ApiException('Failed to get categories: $e');
    }
  }

  /// Obtenir les tags diététiques
  static Future<List<String>> getDietaryTags() async {
    try {
      final response = await ApiService.get('/recipes/dietary-tags');
      final data = jsonDecode(response.body);
      return List<String>.from(data['data']);
    } catch (e) {
      throw ApiException('Failed to get dietary tags: $e');
    }
  }
  /// Obtenir les favoris de l'utilisateur
  static Future<List<RecipeModel>> getFavorites(String? authToken) async {
    try {
      final response = await ApiService.get(
        '/user/favorites',
        authToken: authToken,
      );

      final data = jsonDecode(response.body);
      final List results = data['data'];
      return results.map((e) => RecipeModel.fromJson(e)).toList();
    } catch (e) {
      throw ApiException('Failed to get favorites: $e');
    }
  }

  /// Ajouter un favori
  static Future<List<RecipeModel>> addFavorite(RecipeModel recipe, String? authToken) async {
    try {
      final response = await ApiService.post(
        '/user/favorites',
        body: {'recipe': recipe.toJson()},
        authToken: authToken,
      );

      final data = jsonDecode(response.body);
      final List results = data['data'];
      return results.map((e) => RecipeModel.fromJson(e)).toList();
    } catch (e) {
      throw ApiException('Failed to add favorite: $e');
    }
  }

  /// Supprimer un favori
  static Future<List<RecipeModel>> removeFavorite(String recipeId, String? authToken) async {
    try {
      final response = await ApiService.delete(
        '/user/favorites/$recipeId',
        authToken: authToken,
      );

      final data = jsonDecode(response.body);
      final List results = data['data'];
      return results.map((e) => RecipeModel.fromJson(e)).toList();
    } catch (e) {
      throw ApiException('Failed to remove favorite: $e');
    }
  }
}

/// Modèles de données pour l'API (restés inchangés pour la compatibilité UI)

class AnalysisResult {
  final RecipeModel recipe;
  final AnalysisMetadata analysis;
  final RequestMetadata meta;

  AnalysisResult({
    required this.recipe,
    required this.analysis,
    required this.meta,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    return AnalysisResult(
      recipe: RecipeModel.fromJson(json['data']['recipe']),
      analysis: AnalysisMetadata.fromJson(json['data']['analysis']),
      meta: RequestMetadata.fromJson(json['meta']),
    );
  }
}

class AnalysisMetadata {
  final int processingTimeMs;
  final double confidenceScore;
  final String languageDetected;
  final String videoUrl;

  AnalysisMetadata({
    required this.processingTimeMs,
    required this.confidenceScore,
    required this.languageDetected,
    required this.videoUrl,
  });

  factory AnalysisMetadata.fromJson(Map<String, dynamic> json) {
    return AnalysisMetadata(
      processingTimeMs: json['processing_time_ms'],
      confidenceScore: json['confidence_score'].toDouble(),
      languageDetected: json['language_detected'],
      videoUrl: json['video_url'],
    );
  }
}

class RequestMetadata {
  final String requestId;
  final DateTime timestamp;
  final int processingTimeMs;
  final int quotaRemaining;

  RequestMetadata({
    required this.requestId,
    required this.timestamp,
    required this.processingTimeMs,
    required this.quotaRemaining,
  });

  factory RequestMetadata.fromJson(Map<String, dynamic> json) {
    return RequestMetadata(
      requestId: json['request_id'],
      timestamp: DateTime.parse(json['timestamp']),
      processingTimeMs: json['processing_time_ms'],
      quotaRemaining: json['quota_remaining'],
    );
  }
}

class QuotaInfo {
  final int currentUsage;
  final int limit;
  final int remaining;
  final DateTime resetDate;
  final String tier;
  final Map<String, dynamic>? nextTierInfo;

  QuotaInfo({
    required this.currentUsage,
    required this.limit,
    required this.remaining,
    required this.resetDate,
    required this.tier,
    this.nextTierInfo,
  });

  factory QuotaInfo.fromJson(Map<String, dynamic> json) {
    return QuotaInfo(
      currentUsage: json['current_usage'],
      limit: json['limit'],
      remaining: json['remaining'],
      resetDate: DateTime.parse(json['reset_date']),
      tier: json['tier'],
      nextTierInfo: json['next_tier_info'] ?? {},
    );
  }
}

class UserAnalytics {
  final int totalAnalyses;
  final DateTime memberSince;
  final DateTime lastActivity;
  final String tier;
  final String favoriteLanguage;
  final String avgProcessingTime;
  final String successRate;

  UserAnalytics({
    required this.totalAnalyses,
    required this.memberSince,
    required this.lastActivity,
    required this.tier,
    required this.favoriteLanguage,
    required this.avgProcessingTime,
    required this.successRate,
  });

  factory UserAnalytics.fromJson(Map<String, dynamic> json) {
    return UserAnalytics(
      totalAnalyses: json['totalAnalyses'] ?? 0,
      memberSince: DateTime.parse(json['memberSince'] ?? DateTime.now().toIso8601String()),
      lastActivity: DateTime.parse(json['lastActivity'] ?? DateTime.now().toIso8601String()),
      tier: json['tier'] ?? 'Free',
      favoriteLanguage: json['favoriteLanguage'] ?? 'N/A',
      avgProcessingTime: json['avgProcessingTime'] ?? 'N/A',
      successRate: json['successRate'] ?? 'N/A',
    );
  }
}

class AppConfig {
  final String minAppVersion;
  final int freeAnalysisLimit;
  final bool maintenanceMode;
  final List<String> supportedPlatforms;
  final List<String> supportedLanguages;
  final int maxVideoSizeMB;
  final String estimatedProcessingTime;
  final String apiVersion;

  AppConfig({
    required this.minAppVersion,
    required this.freeAnalysisLimit,
    required this.maintenanceMode,
    required this.supportedPlatforms,
    required this.supportedLanguages,
    required this.maxVideoSizeMB,
    required this.estimatedProcessingTime,
    required this.apiVersion,
  });

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    return AppConfig(
      minAppVersion: json['minAppVersion'] ?? '1.0.0',
      freeAnalysisLimit: json['freeAnalysisLimit'] ?? 5,
      maintenanceMode: json['maintenanceMode'] ?? false,
      supportedPlatforms: List<String>.from(json['supportedPlatforms'] ?? []),
      supportedLanguages: List<String>.from(json['supportedLanguages'] ?? []),
      maxVideoSizeMB: json['maxVideoSizeMB'] ?? 100,
      estimatedProcessingTime: json['estimatedProcessingTime'] ?? 'N/A',
      apiVersion: json['apiVersion'] ?? '1.0.0',
    );
  }
}

class VersionCheck {
  final bool isSupported;
  final String currentVersion;
  final String minRequiredVersion;
  final bool updateRequired;
  final String? updateMessage;

  VersionCheck({
    required this.isSupported,
    required this.currentVersion,
    required this.minRequiredVersion,
    required this.updateRequired,
    this.updateMessage,
  });

  factory VersionCheck.fromJson(Map<String, dynamic> json) {
    return VersionCheck(
      isSupported: json['isSupported'] ?? true,
      currentVersion: json['currentVersion'] ?? '1.0.0',
      minRequiredVersion: json['minRequiredVersion'] ?? '1.0.0',
      updateRequired: json['updateRequired'] ?? false,
      updateMessage: json['updateMessage'],
    );
  }
}
