import 'package:flutter/foundation.dart';

/// Centralized API configuration for Clip2Cook
/// Single source of truth for all backend URLs and API keys.
class ApiConfig {
  ApiConfig._();

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // ⚡ CHANGE THIS TO YOUR VPS IP/DOMAIN BEFORE RELEASE
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  
  /// Production URL — set this to your Hostinger VPS IP or domain
  /// Example: 'http://YOUR_VPS_IP:3000/api/v1'
  static const String _prodBaseUrl = 'http://YOUR_VPS_IP:3000/api/v1';

  /// Physical device testing - CURRENT LOCAL IP
  static const String _localDevBaseUrl = 'http://192.168.100.14:3000/api/v1';

  /// API key for simple authentication
  static const String apiKey = 'Clip2Cook_Secure_Key_2026_Hackathon';

  /// Returns the correct base URL based on environment and platform
  static String get baseUrl {
    if (kReleaseMode) {
      print('ApiConfig: Using PROD URL');
      return _prodBaseUrl;
    }
    
    // In debug mode, handle different platforms
    if (kIsWeb) {
      print('ApiConfig: Using WEB/Localhost URL');
      return 'http://localhost:3000/api/v1';
    }
    
    if (defaultTargetPlatform == TargetPlatform.android) {
      // Trying local IP instead of 10.0.2.2 for better compatibility
      print('ApiConfig: Using ANDROID URL (192.168.100.14)');
      return 'http://192.168.100.14:3000/api/v1';
    }
    
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      print('ApiConfig: Using iOS Simulator URL (localhost)');
      return 'http://localhost:3000/api/v1';
    }

    // Windows, Linux, macOS
    print('ApiConfig: Using DESKTOP/Localhost URL');
    return 'http://localhost:3000/api/v1';
  }

  /// Request timeout for standard API calls
  static const Duration defaultTimeout = Duration(seconds: 30);

  /// Extended timeout for video analysis (can take 2-5 minutes)
  static const Duration analysisTimeout = Duration(minutes: 5);

  /// Supabase project configuration  
  static const String supabaseUrl = 'https://idqqrhkumcdaypdodsdn.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImlkcXFyaGt1bWNkYXlwZG9kc2RuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjkwMzYyOTAsImV4cCI6MjA4NDYxMjI5MH0.LSDOcf1Rc2-99gFvaYC3KN-IJ-j15yylh_g1G9w3ZYo';
}
