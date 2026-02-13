import 'dart:convert';
import 'api_service.dart';

/// Recipe API service for Clip2Cook
/// Matches the actual backend routes in video.routes.js
class RecipeApi {
  
  /// Get recipe categories
  /// Matches GET /api/v1/recipes/categories
  static Future<List<String>> getCategories() async {
    final response = await ApiService.get('/recipes/categories');
    final data = jsonDecode(response.body);
    return List<String>.from(data['data'] ?? []);
  }
  
  /// Get dietary restrictions
  /// Matches GET /api/v1/recipes/dietary-tags
  static Future<List<String>> getDietaryRestrictions() async {
    final response = await ApiService.get('/recipes/dietary-tags');
    final data = jsonDecode(response.body);
    return List<String>.from(data['data'] ?? []);
  }

  // NOTE: Other endpoints (CRUD, Likes, etc.) are placeholders in this MVP version 
  // as the backend is focused on the AI Video -> Recipe transformation flow.
}
