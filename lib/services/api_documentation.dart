/// API Service Documentation for Clip2Cook App
/// 
/// This file contains comprehensive API services for all features:
/// - Authentication (register, login, logout, profile management)
/// - Recipe management (CRUD, search, filters, ratings)
/// - AI processing (video analysis, recipe generation, improvements)
/// - Shopping lists (CRUD, item management, sharing)
/// - User profile (preferences, settings, subscription)
/// 
/// Usage:
/// ```dart
/// import 'package:your_app/services/api_client.dart';
/// 
/// // Initialize API client
/// await ApiClient.initialize();
/// 
/// // Login user
/// final result = await ApiClient.login(
///   email: 'user@example.com',
///   password: 'password123',
/// );
/// 
/// // Get recipes
/// final recipes = await ApiClient.getRecipes(
///   search: 'pasta',
///   categories: ['Italian'],
/// );
/// 
/// // Analyze video
/// final analysis = await ApiClient.analyzeVideo(
///   videoFile: File('path/to/video.mp4'),
///   platform: 'youtube',
/// );
/// ```
/// 
/// Integration with Supabase:
/// 1. Replace the baseUrl in ApiService with your Supabase project URL
/// 2. Update headers to include Supabase auth token
/// 3. Use Supabase client for real-time features
/// 4. Handle Supabase-specific error responses
/// 
/// Error Handling:
/// All API methods throw ApiException with descriptive messages
/// Handle them with try-catch blocks:
/// ```dart
/// try {
///   final result = await ApiClient.someMethod();
/// } on ApiException catch (e) {
///   // Show error to user
///   ScaffoldMessenger.of(context).showSnackBar(
///     SnackBar(content: Text(e.message)),
///   );
/// }
/// ```

/// Authentication Endpoints:
/// - POST /auth/register - Register new user
/// - POST /auth/login - User login
/// - POST /auth/google - Google OAuth login
/// - POST /auth/logout - User logout
/// - POST /auth/refresh - Refresh access token
/// - POST /auth/forgot-password - Send reset email
/// - POST /auth/reset-password - Reset password
/// - PUT /auth/change-password - Change password
/// - GET /auth/me - Get current user
/// - PUT /auth/me - Update user profile
/// 
/// Recipe Endpoints:
/// - GET /recipes - Get all recipes with filters
/// - GET /recipes/:id - Get recipe by ID
/// - POST /recipes/from-video - Create recipe from video
/// - POST /recipes - Create manual recipe
/// - PUT /recipes/:id - Update recipe
/// - DELETE /recipes/:id - Delete recipe
/// - POST /recipes/:id/like - Like/unlike recipe
/// - POST /recipes/:id/save - Save/unsave recipe
/// - POST /recipes/:id/rate - Rate recipe
/// - GET /recipes/:id/reviews - Get recipe reviews
/// - GET /recipes/trending - Get trending recipes
/// - GET /recipes/my-recipes - Get user's recipes
/// - GET /recipes/saved - Get saved recipes
/// - GET /recipes/categories - Get categories
/// - GET /recipes/dietary-restrictions - Get dietary restrictions
/// 
/// AI Processing Endpoints:
/// - POST /ai/analyze-video - Analyze video file
/// - POST /ai/analyze-video-url - Analyze video URL
/// - GET /ai/analysis/:id/status - Get analysis status
/// - GET /ai/analysis/:id/result - Get analysis result
/// - POST /ai/generate-from-ingredients - Generate recipe from ingredients
/// - POST /ai/improve-recipe/:id - Improve existing recipe
/// - POST /ai/nutritional-info - Get nutritional info
/// - POST /ai/cooking-instructions - Get cooking instructions
/// - GET /ai/substitutions - Get ingredient substitutions
/// - GET /ai/cooking-tips/:id - Get cooking tips
/// - POST /ai/validate-recipe - Validate recipe
/// - GET /ai/usage-stats - Get AI usage stats
/// - GET /ai/supported-platforms - Get supported platforms
/// 
/// Shopping List Endpoints:
/// - GET /shopping-lists - Get all shopping lists
/// - GET /shopping-lists/:id - Get shopping list by ID
/// - POST /shopping-lists - Create new shopping list
/// - PUT /shopping-lists/:id - Update shopping list
/// - DELETE /shopping-lists/:id - Delete shopping list
/// - GET /shopping-lists/:id/items - Get items in list
/// - POST /shopping-lists/:id/items - Add item to list
/// - PUT /shopping-lists/:id/items/:itemId - Update item
/// - DELETE /shopping-lists/:id/items/:itemId - Delete item
/// - POST /shopping-lists/:id/items/:itemId/toggle-checked - Toggle item status
/// - POST /shopping-lists/generate-from-recipe - Generate from recipe
/// - POST /shopping-lists/generate-from-recipes - Generate from multiple recipes
/// - GET /shopping-lists/categories - Get categories
/// - POST /shopping-lists/:id/clear-checked - Clear checked items
/// - POST /shopping-lists/:id/share - Share shopping list
/// 
/// User Profile Endpoints:
/// - GET /user/profile - Get user profile
/// - PUT /user/profile - Update user profile
/// - POST /user/avatar - Upload avatar
/// - GET /user/dietary-preferences - Get dietary preferences
/// - PUT /user/dietary-preferences - Update dietary preferences
/// - GET /user/notification-settings - Get notification settings
/// - PUT /user/notification-settings - Update notification settings
/// - GET /user/subscription - Get subscription info
/// - POST /user/subscription/upgrade - Upgrade subscription
/// - POST /user/subscription/cancel - Cancel subscription
/// - GET /user/usage-stats - Get usage statistics
/// - GET /user/cooking-history - Get cooking history
/// - POST /user/cooking-history - Add to cooking history
/// - GET /user/favorites - Get favorite recipes
/// - POST /user/delete-account - Delete account
/// - GET /user/export-data - Export user data

/// Response Format:
/// All responses follow this format:
/// ```json
/// {
///   "success": true,
///   "data": { ... },
///   "message": "Operation completed successfully",
///   "pagination": {
///     "page": 1,
///     "limit": 20,
///     "total": 100,
///     "totalPages": 5
///   }
/// }
/// ```
/// 
/// Error Response Format:
/// ```json
/// {
///   "success": false,
///   "error": {
///     "code": "VALIDATION_ERROR",
///     "message": "Invalid input data",
///     "details": { ... }
///   }
/// }
/// ```

/// Rate Limiting:
/// - 100 requests per minute per user
/// - 1000 requests per hour per user
/// - Rate limit headers included in responses
/// 
/// File Upload Limits:
/// - Video files: Max 100MB, formats: MP4, MOV, AVI
/// - Image files: Max 10MB, formats: JPG, PNG, GIF
/// - Avatar files: Max 5MB, formats: JPG, PNG

/// WebSocket Events (for real-time features):
/// - recipe_analysis_progress
/// - shopping_list_updates
/// - recipe_updates
/// - user_notifications

/// Integration Checklist for Supabase:
/// [ ] Update baseUrl to Supabase project URL
/// [ ] Replace HTTP client with Supabase client
/// [ ] Add Supabase auth integration
/// [ ] Implement real-time subscriptions
/// [ ] Update error handling for Supabase responses
/// [ ] Add Row Level Security (RLS) policies
/// [ ] Configure database schema matching API endpoints
/// [ ] Set up storage buckets for file uploads
/// [ ] Implement edge functions for AI processing
/// [ ] Add database triggers for automated tasks

/// Security Considerations:
/// - All endpoints require authentication except public ones
/// - Input validation on both client and server side
/// - Rate limiting implemented
/// - CORS properly configured
/// - SQL injection prevention
/// - File upload validation
/// - Sensitive data encryption
/// - HTTPS enforced in production

/// Performance Optimization:
/// - Pagination for large datasets
/// - Caching for frequently accessed data
/// - Image optimization and CDN
/// - Lazy loading for lists
/// - Background processing for AI tasks
/// - Database query optimization
/// - Response compression

/// Testing Recommendations:
/// - Unit tests for all API methods
/// - Integration tests with mock server
/// - Error scenario testing
/// - Performance testing
/// - Load testing
/// - Security testing
/// - Real-time feature testing
