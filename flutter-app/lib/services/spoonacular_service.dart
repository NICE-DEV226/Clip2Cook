import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/recipe_model.dart';
import 'api_config.dart';

/// Legacy Spoonacular service refactored to use central API config
class SpoonacularService {
  // Use the central API configuration's base path for recipes
  static String get _baseUrl => '${ApiConfig.baseUrl}/recipes';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<List<RecipeModel>> searchRecipes({
    required String query,
    String? cuisine,
    String? diet,
    String? type,
    String? includeIngredients,
  }) async {
    final token = await _getToken();
    final uri = Uri.parse('$_baseUrl/search').replace(queryParameters: {
      'q': query,
      if (cuisine != null) 'cuisine': cuisine,
      if (diet != null) 'diet': diet,
      if (type != null) 'type': type,
      if (includeIngredients != null) 'includeIngredients': includeIngredients,
    });

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    ).timeout(ApiConfig.defaultTimeout);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final results = data['results'] as List;
      return results.map((e) => RecipeModel.fromSpoonacular(e)).toList();
    } else {
      throw Exception('Failed to load recipes: ${response.statusCode}');
    }
  }

  Future<RecipeModel> getRecipeDetails(String id) async {
    final token = await _getToken();
    
    final response = await http.get(
      Uri.parse('$_baseUrl/spoonacular/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    ).timeout(ApiConfig.defaultTimeout);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return RecipeModel.fromSpoonacular(data);
    } else {
      throw Exception('Failed to load recipe details');
    }
  }
}
