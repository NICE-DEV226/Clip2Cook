import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_api.dart';
import 'recipe_api.dart';
import 'ai_api.dart';
import 'shopping_list_api.dart';
import 'user_api.dart';

class ApiClient {
  static String? _authToken;
  static String? _refreshToken;
  
  // Initialize with stored tokens
  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
    _refreshToken = prefs.getString('refresh_token');
  }
  
  // Save tokens to local storage
  static Future<void> _saveTokens({
    String? authToken,
    String? refreshToken,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    
    if (authToken != null) {
      _authToken = authToken;
      await prefs.setString('auth_token', authToken!);
    }
    
    if (refreshToken != null) {
      _refreshToken = refreshToken;
      await prefs.setString('refresh_token', refreshToken!);
    }
  }
  
  // Clear tokens from local storage
  static Future<void> _clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = null;
    _refreshToken = null;
    await prefs.remove('auth_token');
    await prefs.remove('refresh_token');
  }
  
  // Get current auth token
  static String? get authToken => _authToken;
  
  // Check if user is authenticated
  static bool get isAuthenticated => _authToken != null;
  
  // Authentication methods
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final result = await AuthApi.register(
        name: name,
        email: email,
        password: password,
      );
      
      await _saveTokens(
        authToken: result['token'],
        refreshToken: result['refresh_token'],
      );
      
      return result;
    } catch (e) {
      rethrow;
    }
  }
  
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final result = await AuthApi.login(
        email: email,
        password: password,
      );
      
      await _saveTokens(
        authToken: result['token'],
        refreshToken: result['refresh_token'],
      );
      
      return result;
    } catch (e) {
      rethrow;
    }
  }
  
  static Future<Map<String, dynamic>> loginWithGoogle({
    required String idToken,
  }) async {
    try {
      final result = await AuthApi.loginWithGoogle(idToken: idToken);
      
      await _saveTokens(
        authToken: result['token'],
        refreshToken: result['refresh_token'],
      );
      
      return result;
    } catch (e) {
      rethrow;
    }
  }
  
  static Future<void> logout() async {
    try {
      if (_authToken != null) {
        await AuthApi.logout(authToken: _authToken!);
      }
    } catch (e) {
      // Continue with logout even if API call fails
    } finally {
      await _clearTokens();
    }
  }
  
  static Future<void> forgotPassword({
    required String email,
  }) async {
    return AuthApi.forgotPassword(email: email);
  }
  
  static Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    return AuthApi.resetPassword(token: token, password: password);
  }
  
  // Recipe methods
  static Future<Map<String, dynamic>> getRecipes({
    int page = 1,
    int limit = 20,
    String? search,
    List<String>? categories,
    List<String>? dietaryRestrictions,
    String? sortBy,
    String? sortOrder,
  }) async {
    return RecipeApi.getRecipes(
      authToken: _authToken,
      page: page,
      limit: limit,
      search: search,
      categories: categories,
      dietaryRestrictions: dietaryRestrictions,
      sortBy: sortBy,
      sortOrder: sortOrder,
    );
  }
  
  static Future<Map<String, dynamic>> getRecipeById({
    required String recipeId,
  }) async {
    return RecipeApi.getRecipeById(
      recipeId: recipeId,
      authToken: _authToken,
    );
  }
  
  static Future<Map<String, dynamic>> createRecipeFromVideo({
    required File videoFile,
    String? videoUrl,
    String? title,
    String? description,
  }) async {
    if (_authToken == null) throw Exception('User not authenticated');
    
    return RecipeApi.createRecipeFromVideo(
      authToken: _authToken!,
      videoFile: videoFile,
      videoUrl: videoUrl,
      title: title,
      description: description,
    );
  }
  
  static Future<Map<String, dynamic>> createRecipe({
    required Map<String, dynamic> recipeData,
  }) async {
    if (_authToken == null) throw Exception('User not authenticated');
    
    return RecipeApi.createRecipe(
      authToken: _authToken!,
      recipeData: recipeData,
    );
  }
  
  static Future<Map<String, dynamic>> updateRecipe({
    required String recipeId,
    required Map<String, dynamic> recipeData,
  }) async {
    if (_authToken == null) throw Exception('User not authenticated');
    
    return RecipeApi.updateRecipe(
      authToken: _authToken!,
      recipeId: recipeId,
      recipeData: recipeData,
    );
  }
  
  static Future<void> deleteRecipe({
    required String recipeId,
  }) async {
    if (_authToken == null) throw Exception('User not authenticated');
    
    return RecipeApi.deleteRecipe(
      authToken: _authToken!,
      recipeId: recipeId,
    );
  }
  
  // AI methods
  static Future<Map<String, dynamic>> analyzeVideo({
    File? videoFile,
    String? videoUrl,
    String? platform,
  }) async {
    if (_authToken == null) throw Exception('User not authenticated');
    
    return AiApi.analyzeVideo(
      authToken: _authToken!,
      videoFile: videoFile,
      videoUrl: videoUrl,
      platform: platform,
    );
  }
  
  static Future<Map<String, dynamic>> getAnalysisStatus({
    required String analysisId,
  }) async {
    if (_authToken == null) throw Exception('User not authenticated');
    
    return AiApi.getAnalysisStatus(
      authToken: _authToken!,
      analysisId: analysisId,
    );
  }
  
  static Future<Map<String, dynamic>> getAnalysisResult({
    required String analysisId,
  }) async {
    if (_authToken == null) throw Exception('User not authenticated');
    
    return AiApi.getAnalysisResult(
      authToken: _authToken!,
      analysisId: analysisId,
    );
  }
  
  static Future<Map<String, dynamic>> generateRecipeFromIngredients({
    required List<String> ingredients,
    String? cuisine,
    String? dietaryRestriction,
    String? cookingTime,
  }) async {
    if (_authToken == null) throw Exception('User not authenticated');
    
    return AiApi.generateRecipeFromIngredients(
      authToken: _authToken!,
      ingredients: ingredients,
      cuisine: cuisine,
      dietaryRestriction: dietaryRestriction,
      cookingTime: cookingTime,
    );
  }
  
  // Shopping list methods
  static Future<Map<String, dynamic>> getShoppingLists({
    int page = 1,
    int limit = 20,
  }) async {
    if (_authToken == null) throw Exception('User not authenticated');
    
    return ShoppingListApi.getShoppingLists(
      authToken: _authToken!,
      page: page,
      limit: limit,
    );
  }
  
  static Future<Map<String, dynamic>> createShoppingList({
    required String name,
    String? description,
  }) async {
    if (_authToken == null) throw Exception('User not authenticated');
    
    return ShoppingListApi.createShoppingList(
      authToken: _authToken!,
      name: name,
      description: description,
    );
  }
  
  static Future<Map<String, dynamic>> getShoppingListItems({
    required String listId,
    String? category,
    bool? checked,
  }) async {
    if (_authToken == null) throw Exception('User not authenticated');
    
    return ShoppingListApi.getShoppingListItems(
      authToken: _authToken!,
      listId: listId,
      category: category,
      checked: checked,
    );
  }
  
  static Future<Map<String, dynamic>> addShoppingListItem({
    required String listId,
    required String name,
    required String category,
    int? quantity,
    String? unit,
    String? notes,
  }) async {
    if (_authToken == null) throw Exception('User not authenticated');
    
    return ShoppingListApi.addShoppingListItem(
      authToken: _authToken!,
      listId: listId,
      name: name,
      category: category,
      quantity: quantity,
      unit: unit,
      notes: notes,
    );
  }
  
  // User profile methods
  static Future<Map<String, dynamic>> getProfile() async {
    if (_authToken == null) throw Exception('User not authenticated');
    
    return UserApi.getProfile(authToken: _authToken!);
  }
  
  static Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? email,
    String? bio,
    String? location,
    String? website,
  }) async {
    if (_authToken == null) throw Exception('User not authenticated');
    
    return UserApi.updateProfile(
      authToken: _authToken!,
      name: name,
      email: email,
      bio: bio,
      location: location,
      website: website,
    );
  }
  
  static Future<Map<String, dynamic>> uploadAvatar({
    required File avatarFile,
  }) async {
    if (_authToken == null) throw Exception('User not authenticated');
    
    return UserApi.uploadAvatar(
      authToken: _authToken!,
      avatarFile: avatarFile,
    );
  }
  
  static Future<Map<String, dynamic>> getDietaryPreferences() async {
    if (_authToken == null) throw Exception('User not authenticated');
    
    return UserApi.getDietaryPreferences(authToken: _authToken!);
  }
  
  static Future<Map<String, dynamic>> updateDietaryPreferences({
    required List<String> preferences,
  }) async {
    if (_authToken == null) throw Exception('User not authenticated');
    
    return UserApi.updateDietaryPreferences(
      authToken: _authToken!,
      preferences: preferences,
    );
  }
  
  static Future<Map<String, dynamic>> getSubscriptionInfo() async {
    if (_authToken == null) throw Exception('User not authenticated');
    
    return UserApi.getSubscriptionInfo(authToken: _authToken!);
  }
  
  // Utility methods
  static Future<List<Map<String, dynamic>>> getCategories() async {
    return RecipeApi.getCategories();
  }
  
  static Future<List<Map<String, dynamic>>> getDietaryRestrictions() async {
    return RecipeApi.getDietaryRestrictions();
  }
  
  static Future<List<Map<String, dynamic>>> getSupportedPlatforms() async {
    return AiApi.getSupportedPlatforms();
  }
  
  static Future<List<Map<String, dynamic>>> getShoppingListCategories() async {
    return ShoppingListApi.getCategories();
  }
}
