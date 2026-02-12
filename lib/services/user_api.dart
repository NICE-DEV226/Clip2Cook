import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class UserApi {
  static const String _userPath = '/user';
  
  // Get user profile
  static Future<Map<String, dynamic>> getProfile({
    required String authToken,
  }) async {
    final response = await ApiService.get(
      '$_userPath/profile',
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Update user profile
  static Future<Map<String, dynamic>> updateProfile({
    required String authToken,
    String? name,
    String? email,
    String? bio,
    String? location,
    String? website,
  }) async {
    final body = <String, dynamic>{};
    
    if (name != null) body['name'] = name;
    if (email != null) body['email'] = email;
    if (bio != null) body['bio'] = bio;
    if (location != null) body['location'] = location;
    if (website != null) body['website'] = website;
    
    final response = await ApiService.put(
      '$_userPath/profile',
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Upload avatar
  static Future<Map<String, dynamic>> uploadAvatar({
    required String authToken,
    required File avatarFile,
  }) async {
    final response = await ApiService.uploadFile(
      '$_userPath/avatar',
      avatarFile,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get dietary preferences
  static Future<Map<String, dynamic>> getDietaryPreferences({
    required String authToken,
  }) async {
    final response = await ApiService.get(
      '$_userPath/dietary-preferences',
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Update dietary preferences
  static Future<Map<String, dynamic>> updateDietaryPreferences({
    required String authToken,
    required List<String> preferences,
  }) async {
    final response = await ApiService.put(
      '$_userPath/dietary-preferences',
      body: {
        'preferences': preferences,
      },
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get notification settings
  static Future<Map<String, dynamic>> getNotificationSettings({
    required String authToken,
  }) async {
    final response = await ApiService.get(
      '$_userPath/notification-settings',
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Update notification settings
  static Future<Map<String, dynamic>> updateNotificationSettings({
    required String authToken,
    bool? emailNotifications,
    bool? pushNotifications,
    bool? recipeUpdates,
    bool? shoppingListReminders,
    bool? aiProcessingComplete,
  }) async {
    final body = <String, dynamic>{};
    
    if (emailNotifications != null) body['email_notifications'] = emailNotifications;
    if (pushNotifications != null) body['push_notifications'] = pushNotifications;
    if (recipeUpdates != null) body['recipe_updates'] = recipeUpdates;
    if (shoppingListReminders != null) body['shopping_list_reminders'] = shoppingListReminders;
    if (aiProcessingComplete != null) body['ai_processing_complete'] = aiProcessingComplete;
    
    final response = await ApiService.put(
      '$_userPath/notification-settings',
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get subscription info
  static Future<Map<String, dynamic>> getSubscriptionInfo({
    required String authToken,
  }) async {
    final response = await ApiService.get(
      '$_userPath/subscription',
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Upgrade subscription
  static Future<Map<String, dynamic>> upgradeSubscription({
    required String authToken,
    required String planId,
    String? paymentMethodId,
  }) async {
    final body = <String, dynamic>{
      'plan_id': planId,
    };
    
    if (paymentMethodId != null) body['payment_method_id'] = paymentMethodId;
    
    final response = await ApiService.post(
      '$_userPath/subscription/upgrade',
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }

  // Update Subscription Status (RevenueCat Sync)
  static Future<Map<String, dynamic>> updateSubscriptionStatus({
    required String authToken,
    required bool isPremium,
    DateTime? expireAt,
  }) async {
    final body = <String, dynamic>{
      'is_premium': isPremium,
      'subscription_expire_at': expireAt?.toIso8601String(),
    };
    
    final response = await ApiService.patch(
      '$_userPath/subscription',
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Cancel subscription
  static Future<Map<String, dynamic>> cancelSubscription({
    required String authToken,
    String? reason,
  }) async {
    final body = <String, dynamic>{};
    
    if (reason != null) body['reason'] = reason;
    
    final response = await ApiService.post(
      '$_userPath/subscription/cancel',
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get usage statistics
  static Future<Map<String, dynamic>> getUsageStats({
    required String authToken,
    String? period, // 'week', 'month', 'year'
  }) async {
    final queryParams = <String, String>{};
    
    if (period != null) queryParams['period'] = period;
    
    final response = await ApiService.get(
      '$_userPath/usage-stats',
      authToken: authToken,
      queryParams: queryParams,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get cooking history
  static Future<Map<String, dynamic>> getCookingHistory({
    required String authToken,
    int page = 1,
    int limit = 20,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    
    final response = await ApiService.get(
      '$_userPath/cooking-history',
      authToken: authToken,
      queryParams: queryParams,
    );
    
    return jsonDecode(response.body);
  }
  
  // Add recipe to cooking history
  static Future<Map<String, dynamic>> addToCookingHistory({
    required String authToken,
    required String recipeId,
    String? notes,
    int? rating,
    List<String>? photos,
  }) async {
    final body = <String, dynamic>{
      'recipe_id': recipeId,
    };
    
    if (notes != null) body['notes'] = notes;
    if (rating != null) body['rating'] = rating;
    if (photos != null) body['photos'] = photos;
    
    final response = await ApiService.post(
      '$_userPath/cooking-history',
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Get favorite recipes
  static Future<Map<String, dynamic>> getFavoriteRecipes({
    required String authToken,
    int page = 1,
    int limit = 20,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    
    final response = await ApiService.get(
      '$_userPath/favorites',
      authToken: authToken,
      queryParams: queryParams,
    );
    
    return jsonDecode(response.body);
  }
  
  // Delete account
  static Future<Map<String, dynamic>> deleteAccount({
    required String authToken,
    required String password,
    String? reason,
  }) async {
    final body = <String, dynamic>{
      'password': password,
    };
    
    if (reason != null) body['reason'] = reason;
    
    final response = await ApiService.post(
      '$_userPath/delete-account',
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Export user data
  static Future<Map<String, dynamic>> exportUserData({
    required String authToken,
  }) async {
    final response = await ApiService.get(
      '$_userPath/export-data',
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
}
