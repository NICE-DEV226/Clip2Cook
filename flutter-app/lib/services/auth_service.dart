import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Authentication Service using Supabase
/// Handles login, registration, and session management.
class AuthService {
  final _supabase = Supabase.instance.client;

  // Register new user with Supabase
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    String? name,
  }) async {
    return signUp(email: email, password: password, name: name);
  }

  Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    String? name,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: name != null ? {'full_name': name} : null,
      );

      if (response.user != null) {
        // If session is null, it usually means email confirmation is required
        final hasSession = response.session != null;
        return {
          'success': true,
          'needsConfirmation': !hasSession,
          'user': {
            'id': response.user!.id,
            'email': response.user!.email,
            'name': response.user!.userMetadata?['full_name'] ?? '',
          }
        };
      } else {
        return {
          'success': false,
          'message': 'Registration failed. Please check your email for confirmation.'
        };
      }
    } on AuthException catch (e) {
      return {'success': false, 'message': e.message};
    } catch (e) {
      return {'success': false, 'message': 'Registration error: $e'};
    }
  }

  // Login user with Supabase
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    return signIn(email: email, password: password);
  }

  Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null && response.session != null) {
        final userData = {
          'id': response.user!.id,
          'email': response.user!.email,
          'name': response.user!.userMetadata?['full_name'] ?? '',
        };
        
        // Cache user data locally for offline access
        await _cacheUserData(userData);
        
        return {'success': true, 'user': userData};
      } else {
        return {
          'success': false,
          'message': 'Login failed. User profile not found.'
        };
      }
    } on AuthException catch (e) {
      return {'success': false, 'message': e.message};
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Get current user session
  Future<Map<String, dynamic>?> getCurrentUser() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    return {
      'id': user.id,
      'email': user.email,
      'name': user.userMetadata?['full_name'] ?? '',
    };
  }

  // Logout
  Future<void> logout() async {
    await _supabase.auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_data');
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    return _supabase.auth.currentSession != null;
  }

  // Get JWT token for backend calls
  // This is the token that the backend (app.js) will validate via Supabase Admin SDK
  Future<String?> getToken() async {
    final session = _supabase.auth.currentSession;
    return session?.accessToken;
  }

  // Get stored user data (cached or from Supabase)
  Future<Map<String, dynamic>?> getUserData() async {
    final user = await getCurrentUser();
    if (user != null) return user;

    // Fallback to cached data if offline
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user_data');
    if (userJson != null) {
      return jsonDecode(userJson);
    }
    return null;
  }

  // Private helper to cache user data
  Future<void> _cacheUserData(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', jsonEncode(user));
  }

  // Check if user has completed onboarding
  Future<bool> hasCompletedOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('completed_onboarding') ?? false;
  }

  // Mark onboarding as completed
  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('completed_onboarding', true);
  }

  // Check if this is the first app launch
  Future<bool> isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    final launched = prefs.getBool('has_launched_before') ?? false;
    return !launched;
  }

  // Mark that app has been launched
  Future<void> markAppLaunched() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_launched_before', true);
  }
}
