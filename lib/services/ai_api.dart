import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class AiApi {
  static const String _aiPath = '/ai';
  
  // Analyze video and generate recipe
  static Future<Map<String, dynamic>> analyzeVideo({
    required String authToken,
    File? videoFile,
    String? videoUrl,
    String? platform,
  }) async {
    final fields = <String, String>{};
    
    if (videoUrl != null) {
      fields['video_url'] = videoUrl;
    }
    if (platform != null) fields['platform'] = platform;
    
    if (videoFile != null) {
      final response = await ApiService._uploadFile(
        '$_aiPath/analyze-video',
        videoFile,
        authToken: authToken,
        fields: fields,
      );
      
      return jsonDecode(response.body);
    } else {
      final response = await ApiService._post(
        '$_aiPath/analyze-video-url',
        body: fields,
        authToken: authToken,
      );
      
      return jsonDecode(response.body);
    }
  }
  
  // Get analysis status
  static Future<Map<String, dynamic>> getAnalysisStatus({
    required String authToken,
    required String analysisId,
  }) async {
    final response = await ApiService._get(
      '$_aiPath/analysis/$analysisId/status',
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get analysis result
  static Future<Map<String, dynamic>> getAnalysisResult({
    required String authToken,
    required String analysisId,
  }) async {
    final response = await ApiService._get(
      '$_aiPath/analysis/$analysisId/result',
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Generate recipe from ingredients
  static Future<Map<String, dynamic>> generateRecipeFromIngredients({
    required String authToken,
    required List<String> ingredients,
    String? cuisine,
    String? dietaryRestriction,
    String? cookingTime,
  }) async {
    final body = <String, dynamic>{
      'ingredients': ingredients,
    };
    
    if (cuisine != null) body['cuisine'] = cuisine;
    if (dietaryRestriction != null) body['dietary_restriction'] = dietaryRestriction;
    if (cookingTime != null) body['cooking_time'] = cookingTime;
    
    final response = await ApiService._post(
      '$_aiPath/generate-from-ingredients',
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Improve existing recipe
  static Future<Map<String, dynamic>> improveRecipe({
    required String authToken,
    required String recipeId,
    String? improvementType, // 'healthier', 'faster', 'cheaper', etc.
  }) async {
    final body = <String, dynamic>{};
    
    if (improvementType != null) body['improvement_type'] = improvementType;
    
    final response = await ApiService._post(
      '$_aiPath/improve-recipe/$recipeId',
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get nutritional information
  static Future<Map<String, dynamic>> getNutritionalInfo({
    required String authToken,
    required List<Map<String, dynamic>> ingredients,
  }) async {
    final response = await ApiService._post(
      '$_aiPath/nutritional-info',
      body: {
        'ingredients': ingredients,
      },
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get cooking instructions
  static Future<Map<String, dynamic>> getCookingInstructions({
    required String authToken,
    required List<Map<String, dynamic>> ingredients,
    String? cookingMethod,
    String? equipment,
  }) async {
    final body = <String, dynamic>{
      'ingredients': ingredients,
    };
    
    if (cookingMethod != null) body['cooking_method'] = cookingMethod;
    if (equipment != null) body['equipment'] = equipment;
    
    final response = await ApiService._post(
      '$_aiPath/cooking-instructions',
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get ingredient substitutions
  static Future<Map<String, dynamic>> getIngredientSubstitutions({
    required String authToken,
    required String ingredient,
    String? dietaryRestriction,
  }) async {
    final queryParams = <String, String>{
      'ingredient': ingredient,
    };
    
    if (dietaryRestriction != null) {
      queryParams['dietary_restriction'] = dietaryRestriction;
    }
    
    final response = await ApiService._get(
      '$_aiPath/substitutions',
      authToken: authToken,
      queryParams: queryParams,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get cooking tips
  static Future<Map<String, dynamic>> getCookingTips({
    required String authToken,
    required String recipeId,
  }) async {
    final response = await ApiService._get(
      '$_aiPath/cooking-tips/$recipeId',
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Validate recipe
  static Future<Map<String, dynamic>> validateRecipe({
    required String authToken,
    required Map<String, dynamic> recipeData,
  }) async {
    final response = await ApiService._post(
      '$_aiPath/validate-recipe',
      body: recipeData,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get AI usage statistics
  static Future<Map<String, dynamic>> getAiUsageStats({
    required String authToken,
  }) async {
    final response = await ApiService._get(
      '$_aiPath/usage-stats',
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get supported platforms
  static Future<List<Map<String, dynamic>>> getSupportedPlatforms() async {
    final response = await ApiService._get('$_aiPath/supported-platforms');
    
    final data = jsonDecode(response.body);
    return List<Map<String, dynamic>>.from(data['platforms']);
  }
}
