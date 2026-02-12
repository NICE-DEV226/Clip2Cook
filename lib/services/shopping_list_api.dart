import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class ShoppingListApi {
  static const String _shoppingPath = '/shopping-lists';
  
  // Get all shopping lists
  static Future<Map<String, dynamic>> getShoppingLists({
    required String authToken,
    int page = 1,
    int limit = 20,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    
    final response = await ApiService._get(
      _shoppingPath,
      authToken: authToken,
      queryParams: queryParams,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get shopping list by ID
  static Future<Map<String, dynamic>> getShoppingListById({
    required String authToken,
    required String listId,
  }) async {
    final response = await ApiService._get(
      '$_shoppingPath/$listId',
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Create new shopping list
  static Future<Map<String, dynamic>> createShoppingList({
    required String authToken,
    required String name,
    String? description,
  }) async {
    final body = <String, dynamic>{
      'name': name,
    };
    
    if (description != null) body['description'] = description;
    
    final response = await ApiService._post(
      _shoppingPath,
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Update shopping list
  static Future<Map<String, dynamic>> updateShoppingList({
    required String authToken,
    required String listId,
    String? name,
    String? description,
  }) async {
    final body = <String, dynamic>{};
    
    if (name != null) body['name'] = name;
    if (description != null) body['description'] = description;
    
    final response = await ApiService._put(
      '$_shoppingPath/$listId',
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Delete shopping list
  static Future<void> deleteShoppingList({
    required String authToken,
    required String listId,
  }) async {
    await ApiService._delete(
      '$_shoppingPath/$listId',
      authToken: authToken,
    );
  }
  
  // Get items in shopping list
  static Future<Map<String, dynamic>> getShoppingListItems({
    required String authToken,
    required String listId,
    String? category,
    bool? checked,
  }) async {
    final queryParams = <String, String>{};
    
    if (category != null) queryParams['category'] = category;
    if (checked != null) queryParams['checked'] = checked.toString();
    
    final response = await ApiService._get(
      '$_shoppingPath/$listId/items',
      authToken: authToken,
      queryParams: queryParams,
    );
    
    return jsonDecode(response.body);
  }
  
  // Add item to shopping list
  static Future<Map<String, dynamic>> addShoppingListItem({
    required String authToken,
    required String listId,
    required String name,
    required String category,
    int? quantity,
    String? unit,
    String? notes,
  }) async {
    final body = <String, dynamic>{
      'name': name,
      'category': category,
    };
    
    if (quantity != null) body['quantity'] = quantity;
    if (unit != null) body['unit'] = unit;
    if (notes != null) body['notes'] = notes;
    
    final response = await ApiService._post(
      '$_shoppingPath/$listId/items',
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Update shopping list item
  static Future<Map<String, dynamic>> updateShoppingListItem({
    required String authToken,
    required String listId,
    required String itemId,
    String? name,
    String? category,
    int? quantity,
    String? unit,
    String? notes,
    bool? checked,
  }) async {
    final body = <String, dynamic>{};
    
    if (name != null) body['name'] = name;
    if (category != null) body['category'] = category;
    if (quantity != null) body['quantity'] = quantity;
    if (unit != null) body['unit'] = unit;
    if (notes != null) body['notes'] = notes;
    if (checked != null) body['checked'] = checked;
    
    final response = await ApiService._put(
      '$_shoppingPath/$listId/items/$itemId',
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Delete shopping list item
  static Future<void> deleteShoppingListItem({
    required String authToken,
    required String listId,
    required String itemId,
  }) async {
    await ApiService._delete(
      '$_shoppingPath/$listId/items/$itemId',
      authToken: authToken,
    );
  }
  
  // Toggle item checked status
  static Future<Map<String, dynamic>> toggleItemChecked({
    required String authToken,
    required String listId,
    required String itemId,
  }) async {
    final response = await ApiService._post(
      '$_shoppingPath/$listId/items/$itemId/toggle-checked',
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Generate shopping list from recipe
  static Future<Map<String, dynamic>> generateFromRecipe({
    required String authToken,
    required String recipeId,
    int? servings,
  }) async {
    final body = <String, dynamic>{
      'recipe_id': recipeId,
    };
    
    if (servings != null) body['servings'] = servings;
    
    final response = await ApiService._post(
      '$_shoppingPath/generate-from-recipe',
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Generate shopping list from multiple recipes
  static Future<Map<String, dynamic>> generateFromRecipes({
    required String authToken,
    required List<String> recipeIds,
    int? servings,
  }) async {
    final body = <String, dynamic>{
      'recipe_ids': recipeIds,
    };
    
    if (servings != null) body['servings'] = servings;
    
    final response = await ApiService._post(
      '$_shoppingPath/generate-from-recipes',
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get shopping list categories
  static Future<List<Map<String, dynamic>>> getCategories() async {
    final response = await ApiService._get('$_shoppingPath/categories');
    
    final data = jsonDecode(response.body);
    return List<Map<String, dynamic>>.from(data['categories']);
  }
  
  // Clear checked items
  static Future<Map<String, dynamic>> clearCheckedItems({
    required String authToken,
    required String listId,
  }) async {
    final response = await ApiService._post(
      '$_shoppingPath/$listId/clear-checked',
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Share shopping list
  static Future<Map<String, dynamic>> shareShoppingList({
    required String authToken,
    required String listId,
    String? email,
  }) async {
    final body = <String, dynamic>{};
    
    if (email != null) body['email'] = email;
    
    final response = await ApiService._post(
      '$_shoppingPath/$listId/share',
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
}
