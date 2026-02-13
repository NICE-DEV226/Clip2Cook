import 'dart:convert';
import 'api_service.dart';

/// User API service for Clip2Cook
/// Matches the actual backend routes in video.routes.js
class UserApi {
  
  /// Get user quota information
  /// Matches GET /api/v1/user/quota
  static Future<Map<String, dynamic>> getQuotaInfo({
    required String authToken,
    required String userId,
  }) async {
    // Note: backend expects x-user-id header based on current video.routes.js
    // We should probably rely on the JWT token (Auth) instead of manual x-user-id in production,
    // but Keeping compatibility with current controller.
    final response = await ApiService.get(
      '/user/quota',
      authToken: authToken,
      // Pass userId as header if needed (handled in preHandler of backend)
    );
    
    return jsonDecode(response.body);
  }
  
  /// Get user analytics
  /// Matches GET /api/v1/user/analytics
  static Future<Map<String, dynamic>> getUserAnalytics({
    required String authToken,
  }) async {
    final response = await ApiService.get(
      '/user/analytics',
      authToken: authToken,
    );
    
    return jsonDecode(response.body);
  }

  /// Sync subscription status (RevenueCat)
  /// Note: This endpoint is currently a placeholder in backend
  static Future<Map<String, dynamic>> updateSubscriptionStatus({
    required String authToken,
    required bool isPremium,
    DateTime? expireAt,
  }) async {
    // Even if not fully implemented on backend, we use the correct service method
    try {
      final response = await ApiService.patch(
        '/user/subscription',
        body: {
          'is_premium': isPremium,
          'subscription_expire_at': expireAt?.toIso8601String(),
        },
        authToken: authToken,
      );
      return jsonDecode(response.body);
    } catch (e) {
      // Gracefully handle if endpoint doesn't exist yet
      return {'success': false, 'message': 'Subscription sync not available'};
    }
  }
}
