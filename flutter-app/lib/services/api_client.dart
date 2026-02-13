import 'dart:io';
import 'auth_service.dart';
import 'recipe_api.dart';
import 'ai_api.dart';
import 'user_api.dart';

/// Legacy ApiClient refactored to use the new Service architecture.
/// This ensures compatibility with existing UI code while using the new Supabase-based AuthService.
class ApiClient {
  static final AuthService _authService = AuthService();
  
  // Get current auth token from AuthService (Supabase JWT)
  static Future<String?> get authToken async => await _authService.getToken();
  
  // Check if user is authenticated via AuthService
  static Future<bool> get isAuthenticated async => await _authService.isLoggedIn();
  
  // Authentication methods (forwarded to AuthService)
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    return _authService.register(email: email, password: password, name: name);
  }
  
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    return _authService.login(email: email, password: password);
  }
  
  static Future<void> logout() async {
    await _authService.logout();
  }
  
  // AI methods (forwarded to AiApi)
  static Future<Map<String, dynamic>> analyzeVideo({
    String? videoUrl,
    String? platform,
    String? language,
  }) async {
    final token = await _authService.getToken();
    if (token == null) throw Exception('User not authenticated');
    
    return AiApi.analyzeVideo(
      authToken: token,
      videoUrl: videoUrl,
      platform: platform,
      language: language,
    );
  }
  
  // User profile methods (forwarded to UserApi)
  static Future<Map<String, dynamic>> getProfile() async {
    final token = await _authService.getToken();
    if (token == null) throw Exception('User not authenticated');
    
    return UserApi.getUserAnalytics(authToken: token);
  }
  
  // Utility methods
  static Future<List<String>> getCategories() async {
    return RecipeApi.getCategories();
  }
  
  static Future<List<String>> getDietaryRestrictions() async {
    return RecipeApi.getDietaryRestrictions();
  }
  
  static Future<List<Map<String, dynamic>>> getSupportedPlatforms() async {
    return AiApi.getSupportedPlatforms();
  }
}
