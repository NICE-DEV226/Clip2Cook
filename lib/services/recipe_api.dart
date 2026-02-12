import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class RecipeApi {
  static const String _recipesPath = '/recipes';
  
  // Get all recipes with filters
  static Future<Map<String, dynamic>> getRecipes({
    String? authToken,
    int page = 1,
    int limit = 20,
    String? search,
    List<String>? categories,
    List<String>? dietaryRestrictions,
    String? sortBy,
    String? sortOrder,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    
    if (search != null) queryParams['search'] = search;
    if (categories != null && categories.isNotEmpty) {
      queryParams['categories'] = categories.join(',');
    }
    if (dietaryRestrictions != null && dietaryRestrictions.isNotEmpty) {
      queryParams['dietary_restrictions'] = dietaryRestrictions.join(',');
    }
    if (sortBy != null) queryParams['sort_by'] = sortBy;
    if (sortOrder != null) queryParams['sort_order'] = sortOrder;
    
    final response = await ApiService._get(
      _recipesPath,
      authToken: authToken,
      queryParams: queryParams,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get recipe by ID
  static Future<Map<String, dynamic>> getRecipeById({
    required String recipeId,
    String? authToken,
  }) async {
    final response = await ApiService._get(
      '$_recipesPath/$recipeId',
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Create new recipe from video
  static Future<Map<String, dynamic>> createRecipeFromVideo({
    required String authToken,
    required File videoFile,
    String? videoUrl,
    String? title,
    String? description,
  }) async {
    final fields = <String, String>{};
    
    if (videoUrl != null) fields['video_url'] = videoUrl;
    if (title != null) fields['title'] = title;
    if (description != null) fields['description'] = description;
    
    final response = await ApiService._uploadFile(
      '$_recipesPath/from-video',
      videoFile,
      authToken: authToken,
      fields: fields,
    );
    
    return jsonDecode(response.body);
  }
  
  // Create new recipe manually
  static Future<Map<String, dynamic>> createRecipe({
    required String authToken,
    required Map<String, dynamic> recipeData,
  }) async {
    final response = await ApiService._post(
      _recipesPath,
      body: recipeData,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Update recipe
  static Future<Map<String, dynamic>> updateRecipe({
    required String authToken,
    required String recipeId,
    required Map<String, dynamic> recipeData,
  }) async {
    final response = await ApiService._put(
      '$_recipesPath/$recipeId',
      body: recipeData,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Delete recipe
  static Future<void> deleteRecipe({
    required String authToken,
    required String recipeId,
  }) async {
    await ApiService._delete(
      '$_recipesPath/$recipeId',
      authToken: authToken,
    );
  }
  
  // Like/unlike recipe
  static Future<Map<String, dynamic>> toggleLike({
    required String authToken,
    required String recipeId,
  }) async {
    final response = await ApiService._post(
      '$_recipesPath/$recipeId/like',
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Save/unsave recipe
  static Future<Map<String, dynamic>> toggleSave({
    required String authToken,
    required String recipeId,
  }) async {
    final response = await ApiService._post(
      '$_recipesPath/$recipeId/save',
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Rate recipe
  static Future<Map<String, dynamic>> rateRecipe({
    required String authToken,
    required String recipeId,
    required int rating,
    String? review,
  }) async {
    final body = <String, dynamic>{
      'rating': rating,
    };
    
    if (review != null) body['review'] = review;
    
    final response = await ApiService._post(
      '$_recipesPath/$recipeId/rate',
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get recipe reviews
  static Future<Map<String, dynamic>> getRecipeReviews({
    required String recipeId,
    int page = 1,
    int limit = 10,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    
    final response = await ApiService._get(
      '$_recipesPath/$recipeId/reviews',
      queryParams: queryParams,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get trending recipes
  static Future<Map<String, dynamic>> getTrendingRecipes({
    int limit = 10,
  }) async {
    final queryParams = <String, String>{
      'limit': limit.toString(),
    };
    
    final response = await ApiService._get(
      '$_recipesPath/trending',
      queryParams: queryParams,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get user's recipes
  static Future<Map<String, dynamic>> getUserRecipes({
    required String authToken,
    int page = 1,
    int limit = 20,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    
    final response = await ApiService._get(
      '$_recipesPath/my-recipes',
      authToken: authToken,
      queryParams: queryParams,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get saved recipes
  static Future<Map<String, dynamic>> getSavedRecipes({
    required String authToken,
    int page = 1,
    int limit = 20,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    
    final response = await ApiService._get(
      '$_recipesPath/saved',
      authToken: authToken,
      queryParams: queryParams,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get recipe categories
  static Future<List<Map<String, dynamic>>> getCategories() async {
    final response = await ApiService._get('$_recipesPath/categories');
    
    final data = jsonDecode(response.body);
    return List<Map<String, dynamic>>.from(data['categories']);
  }
  
  // Get dietary restrictions
  static Future<List<Map<String, dynamic>>> getDietaryRestrictions() async {
    final response = await ApiService._get('$_recipesPath/dietary-restrictions');
    
    final data = jsonDecode(response.body);
    return List<Map<String, dynamic>>.from(data['restrictions']);
  }
}
