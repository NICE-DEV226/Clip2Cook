import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/recipe_model.dart';

class SpoonacularService {
  final String _baseUrl = 'http://192.168.100.203:3000/api/v1/recipes';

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

    print('SEARCHING SPOONACULAR: $uri');

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    print('Spoonacular Response (${response.statusCode}): ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final results = data['results'] as List;
      // complexSearch results might not have all fields for full details, 
      // but we populate what we can. 
      // Note: backend spoonacular.service uses 'addRecipeInformation: true' 
      // so we should get most fields.
      return results.map((e) => RecipeModel.fromSpoonacular(e)).toList();
    } else {
      print('Spoonacular Error: ${response.statusCode} - ${response.body}');
      throw Exception('Failed to load recipes: ${response.statusCode}');
    }
  }

  Future<RecipeModel> getRecipeDetails(String id) async {
    final token = await _getToken();
    print('FETCHING DETAILS for $id: $_baseUrl/spoonacular/$id');

    final response = await http.get(
      Uri.parse('$_baseUrl/spoonacular/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      
      // Debug logging
      print('DETAILS RECEIVED for $id');
      print('- Ingredients raw: ${data['extendedIngredients']?.length}');
      print('- Instructions raw: ${data['analyzedInstructions']?.length}');
      if (data['nutrition'] != null && data['nutrition']['nutrients'] != null) {
         print('- Nutrition nutrients count: ${(data['nutrition']['nutrients'] as List).length}');
      } else {
         print('- Nutrition missing or empty');
      }

      return RecipeModel.fromSpoonacular(data);
    } else {
      print('Error fetching details: ${response.statusCode} - ${response.body}');
      throw Exception('Failed to load recipe details');
    }
  }
}
