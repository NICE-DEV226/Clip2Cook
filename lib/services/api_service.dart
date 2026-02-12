import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

/// API Service for Clip2Cook Backend
/// Base URL: http://10.0.2.2:3000/api/v1 (Android emulator)
/// For iOS simulator use: http://localhost:3000/api/v1
class ApiService {
  static const String baseUrl = 'http://192.168.100.203:3000/api/v1'; // Local IP for physical device
  static const Duration timeout = Duration(seconds: 30);
  
  // Headers
  static Map<String, String> _getHeaders({String? authToken}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    if (authToken != null) {
      headers['Authorization'] = 'Bearer $authToken';
    }
    
    return headers;
  }

  // Generic HTTP methods
  static Future<http.Response> get(
    String endpoint, {
    String? authToken,
    Map<String, String>? queryParams,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint').replace(queryParameters: queryParams);
    
    try {
      final response = await http
          .get(uri, headers: _getHeaders(authToken: authToken))
          .timeout(timeout);
      
      return _handleResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on HttpException {
      throw ApiException('Server error. Please try again later.');
    } catch (e) {
      throw ApiException('An unexpected error occurred: $e');
    }
  }

  static Future<http.Response> post(
    String endpoint, {
    Map<String, dynamic>? body,
    String? authToken,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    
    try {
      final response = await http
          .post(
            uri,
            headers: _getHeaders(authToken: authToken),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(timeout);
      
      return _handleResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on HttpException {
      throw ApiException('Server error. Please try again later.');
    } catch (e) {
      throw ApiException('An unexpected error occurred: $e');
    }
  }

  static Future<http.Response> put(
    String endpoint, {
    Map<String, dynamic>? body,
    String? authToken,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    
    try {
      final response = await http
          .put(
            uri,
            headers: _getHeaders(authToken: authToken),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(timeout);
      
      return _handleResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on HttpException {
      throw ApiException('Server error. Please try again later.');
    } catch (e) {
      throw ApiException('An unexpected error occurred: $e');
    }
  }

  static Future<http.Response> delete(
    String endpoint, {
    String? authToken,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    
    try {
      final response = await http
          .delete(uri, headers: _getHeaders(authToken: authToken))
          .timeout(timeout);
      
      return _handleResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on HttpException {
      throw ApiException('Server error. Please try again later.');
    } catch (e) {
      throw ApiException('An unexpected error occurred: $e');
    }
  }

  static Future<http.Response> patch(
    String endpoint, {
    Map<String, dynamic>? body,
    String? authToken,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    
    try {
      final response = await http
          .patch(
            uri,
            headers: _getHeaders(authToken: authToken),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(timeout);
      
      return _handleResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on HttpException {
      throw ApiException('Server error. Please try again later.');
    } catch (e) {
      throw ApiException('An unexpected error occurred: $e');
    }
  }

  static Future<http.Response> uploadFile(
    String endpoint,
    File file, {
    String? authToken,
    Map<String, String>? fields,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final request = http.MultipartRequest('POST', uri);
    
    // Add headers
    request.headers.addAll(_getHeaders(authToken: authToken));
    
    // Add fields
    if (fields != null) {
      fields.forEach((key, value) {
        request.fields[key] = value;
      });
    }
    
    // Add file
    final fileBytes = await file.readAsBytes();
    final multipartFile = http.MultipartFile.fromBytes(
      'file',
      fileBytes,
      filename: file.path.split('/').last,
    );
    request.files.add(multipartFile);
    
    try {
      final streamedResponse = await request.send().timeout(timeout);
      final response = await http.Response.fromStream(streamedResponse);
      return _handleResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on HttpException {
      throw ApiException('Server error. Please try again later.');
    } catch (e) {
      throw ApiException('An unexpected error occurred: $e');
    }
  }

  static http.Response _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    } else {
      String message = 'Request failed';
      try {
        final errorData = jsonDecode(response.body);
        message = errorData['message'] ?? message;
      } catch (e) {
        // If JSON parsing fails, use status code based messages
        message = _getErrorMessage(response.statusCode);
      }
      
      throw ApiException(message, statusCode: response.statusCode);
    }
  }

  static String _getErrorMessage(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Bad request. Please check your input.';
      case 401:
        return 'Unauthorized. Please login again.';
      case 403:
        return 'Forbidden. You don\'t have permission to access this resource.';
      case 404:
        return 'Not found. The requested resource doesn\'t exist.';
      case 429:
        return 'Too many requests. Please try again later.';
      case 500:
        return 'Internal server error. Please try again later.';
      case 502:
        return 'Bad gateway. Please try again later.';
      case 503:
        return 'Service unavailable. Please try again later.';
      default:
        return 'Request failed with status code: $statusCode';
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  
  ApiException(this.message, {this.statusCode});
  
  @override
  String toString() => message;
}
