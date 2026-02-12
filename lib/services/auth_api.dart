import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class AuthApi {
  static const String _authPath = '/auth';
  
  // Register new user
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await ApiService._post(
      '$_authPath/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
      },
    );
    
    final data = jsonDecode(response.body);
    return {
      'user': data['user'],
      'token': data['token'],
    };
  }
  
  // Login user
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiService._post(
      '$_authPath/login',
      body: {
        'email': email,
        'password': password,
      },
    );
    
    final data = jsonDecode(response.body);
    return {
      'user': data['user'],
      'token': data['token'],
    };
  }
  
  // Login with Google
  static Future<Map<String, dynamic>> loginWithGoogle({
    required String idToken,
  }) async {
    final response = await ApiService._post(
      '$_authPath/google',
      body: {
        'id_token': idToken,
      },
    );
    
    final data = jsonDecode(response.body);
    return {
      'user': data['user'],
      'token': data['token'],
    };
  }
  
  // Logout user
  static Future<void> logout({
    required String authToken,
  }) async {
    await ApiService._post(
      '$_authPath/logout',
      authToken: authToken,
    );
  }
  
  // Refresh token
  static Future<String> refreshToken({
    required String refreshToken,
  }) async {
    final response = await ApiService._post(
      '$_authPath/refresh',
      body: {
        'refresh_token': refreshToken,
      },
    );
    
    final data = jsonDecode(response.body);
    return data['token'];
  }
  
  // Forgot password
  static Future<void> forgotPassword({
    required String email,
  }) async {
    await ApiService._post(
      '$_authPath/forgot-password',
      body: {
        'email': email,
      },
    );
  }
  
  // Reset password
  static Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    await ApiService._post(
      '$_authPath/reset-password',
      body: {
        'token': token,
        'password': password,
      },
    );
  }
  
  // Change password
  static Future<void> changePassword({
    required String authToken,
    required String currentPassword,
    required String newPassword,
  }) async {
    await ApiService._post(
      '$_authPath/change-password',
      authToken: authToken,
      body: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
    );
  }
  
  // Get current user
  static Future<Map<String, dynamic>> getCurrentUser({
    required String authToken,
  }) async {
    final response = await ApiService._get(
      '$_authPath/me',
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
  
  // Update user profile
  static Future<Map<String, dynamic>> updateProfile({
    required String authToken,
    String? name,
    String? email,
    String? avatar,
  }) async {
    final body = <String, dynamic>{};
    
    if (name != null) body['name'] = name;
    if (email != null) body['email'] = email;
    if (avatar != null) body['avatar'] = avatar;
    
    final response = await ApiService._put(
      '$_authPath/me',
      body: body,
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }
}
