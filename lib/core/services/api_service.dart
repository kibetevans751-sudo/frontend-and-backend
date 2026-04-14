import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';
import '../constants/api_endpoints.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final _storage = const FlutterSecureStorage();
  final _logger = Logger();
  
  String? _accessToken;
  String? _refreshToken;

  // Token management
  Future<void> setTokens({required String access, required String refresh}) async {
    _accessToken = access;
    _refreshToken = refresh;
    await _storage.write(key: 'access_token', value: access);
    await _storage.write(key: 'refresh_token', value: refresh);
  }

  Future<void> loadTokens() async {
    _accessToken = await _storage.read(key: 'access_token');
    _refreshToken = await _storage.read(key: 'refresh_token');
  }

  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
  }

  bool get isAuthenticated => _accessToken != null;

  // HTTP Headers
  Map<String, String> get _headers {
    final headers = {'Content-Type': 'application/json'};
    if (_accessToken != null) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }
    return headers;
  }

  // Handle errors
  String _handleError(http.Response response) {
    _logger.e('API Error: ${response.statusCode} - ${response.body}');
    
    try {
      final data = json.decode(response.body);
      if (data is Map) {
        if (data.containsKey('detail')) return data['detail'];
        if (data.containsKey('error')) return data['error'];
        
        // Handle field-specific errors first for better feedback
        if (data.containsKey('errors') && data['errors'] is Map) {
          final errors = data['errors'] as Map;
          for (var entry in errors.entries) {
            if (entry.value is List && (entry.value as List).isNotEmpty) {
              return '${entry.value[0]}';
            }
          }
        }

        if (data.containsKey('message')) return data['message'];
        for (var entry in data.entries) {
          if (entry.value is List && (entry.value as List).isNotEmpty) {
            return '${entry.key}: ${entry.value[0]}';
          }
        }
      }
    } catch (e) {
      _logger.e('Error parsing error response: $e');
    }
    
    return 'An error occurred. Please try again.';
  }

  // Refresh access token
  Future<bool> _refreshAccessToken() async {
    if (_refreshToken == null) return false;
    
    try {
      final response = await http.post(
        Uri.parse(ApiEndpoints.getUrl(ApiEndpoints.refreshToken)),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'refresh': _refreshToken}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _accessToken = data['access'];
        await _storage.write(key: 'access_token', value: _accessToken!);
        return true;
      }
      return false;
    } catch (e) {
      _logger.e('Token refresh failed: $e');
      return false;
    }
  }

  // GET request
  Future<ApiResponse> get(String endpoint, {Map<String, dynamic>? queryParams}) async {
    await loadTokens();
    
    try {
      String url = ApiEndpoints.getUrl(endpoint);
      if (queryParams != null && queryParams.isNotEmpty) {
        url = ApiEndpoints.getUrlWithQuery(endpoint, queryParams);
      }

      _logger.d('GET: $url');
      var response = await http.get(Uri.parse(url), headers: _headers);

      // Retry with refreshed token if unauthorized
      if (response.statusCode == 401) {
        if (await _refreshAccessToken()) {
          response = await http.get(Uri.parse(url), headers: _headers);
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return ApiResponse(success: true, data: data);
      } else {
        return ApiResponse(success: false, error: _handleError(response));
      }
    } catch (e) {
      _logger.e('GET Error: $e');
      return ApiResponse(success: false, error: 'Connection error. Please check your internet.');
    }
  }

  // POST request
  Future<ApiResponse> post(String endpoint, {Map<String, dynamic>? body}) async {
    await loadTokens();
    
    try {
      final url = ApiEndpoints.getUrl(endpoint);
      _logger.d('POST: $url');
      _logger.d('Body: $body');

      var response = await http.post(
        Uri.parse(url),
        headers: _headers,
        body: json.encode(body ?? {}),
      );

      if (response.statusCode == 401) {
        if (await _refreshAccessToken()) {
          response = await http.post(
            Uri.parse(url),
            headers: _headers,
            body: json.encode(body ?? {}),
          );
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return ApiResponse(success: true, data: data);
      } else {
        return ApiResponse(success: false, error: _handleError(response));
      }
    } catch (e) {
      _logger.e('POST Error: $e');
      return ApiResponse(success: false, error: 'Connection error. Please check your internet.');
    }
  }

  // PUT request
  Future<ApiResponse> put(String endpoint, {Map<String, dynamic>? body}) async {
    await loadTokens();
    
    try {
      final url = ApiEndpoints.getUrl(endpoint);
      _logger.d('PUT: $url');

      var response = await http.put(
        Uri.parse(url),
        headers: _headers,
        body: json.encode(body ?? {}),
      );

      if (response.statusCode == 401) {
        if (await _refreshAccessToken()) {
          response = await http.put(
            Uri.parse(url),
            headers: _headers,
            body: json.encode(body ?? {}),
          );
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return ApiResponse(success: true, data: data);
      } else {
        return ApiResponse(success: false, error: _handleError(response));
      }
    } catch (e) {
      _logger.e('PUT Error: $e');
      return ApiResponse(success: false, error: 'Connection error. Please check your internet.');
    }
  }

  // PATCH request
  Future<ApiResponse> patch(String endpoint, {Map<String, dynamic>? body}) async {
    await loadTokens();
    
    try {
      final url = ApiEndpoints.getUrl(endpoint);
      _logger.d('PATCH: $url');

      var response = await http.patch(
        Uri.parse(url),
        headers: _headers,
        body: json.encode(body ?? {}),
      );

      if (response.statusCode == 401) {
        if (await _refreshAccessToken()) {
          response = await http.patch(
            Uri.parse(url),
            headers: _headers,
            body: json.encode(body ?? {}),
          );
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return ApiResponse(success: true, data: data);
      } else {
        return ApiResponse(success: false, error: _handleError(response));
      }
    } catch (e) {
      _logger.e('PATCH Error: $e');
      return ApiResponse(success: false, error: 'Connection error. Please check your internet.');
    }
  }

  // DELETE request
  Future<ApiResponse> delete(String endpoint) async {
    await loadTokens();
    
    try {
      final url = ApiEndpoints.getUrl(endpoint);
      _logger.d('DELETE: $url');

      var response = await http.delete(Uri.parse(url), headers: _headers);

      if (response.statusCode == 401) {
        if (await _refreshAccessToken()) {
          response = await http.delete(Uri.parse(url), headers: _headers);
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isNotEmpty) {
          final data = json.decode(response.body);
          return ApiResponse(success: true, data: data);
        }
        return ApiResponse(success: true);
      } else {
        return ApiResponse(success: false, error: _handleError(response));
      }
    } catch (e) {
      _logger.e('DELETE Error: $e');
      return ApiResponse(success: false, error: 'Connection error. Please check your internet.');
    }
  }

  // MULTIPART request
  Future<ApiResponse> postMultipart(
    String endpoint, {
    Map<String, String>? fields,
    List<http.MultipartFile>? files,
  }) async {
    await loadTokens();
    
    try {
      final url = ApiEndpoints.getUrl(endpoint);
      _logger.d('MULTIPART POST: $url');

      var request = http.MultipartRequest('POST', Uri.parse(url));
      
      // Add Headers
      if (_accessToken != null) {
        request.headers['Authorization'] = 'Bearer $_accessToken';
      }
      
      // Add Fields
      if (fields != null) {
        request.fields.addAll(fields);
      }
      
      // Add Files
      if (files != null) {
        request.files.addAll(files);
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 401) {
        if (await _refreshAccessToken()) {
          request = http.MultipartRequest('POST', Uri.parse(url));
          if (_accessToken != null) {
            request.headers['Authorization'] = 'Bearer $_accessToken';
          }
          if (fields != null) request.fields.addAll(fields);
          if (files != null) request.files.addAll(files);
          
          streamedResponse = await request.send();
          response = await http.Response.fromStream(streamedResponse);
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return ApiResponse(success: true, data: data);
      } else {
        return ApiResponse(success: false, error: _handleError(response));
      }
    } catch (e) {
      _logger.e('Multipart Error: $e');
      return ApiResponse(success: false, error: 'Connection error. Please check your internet.');
    }
  }

  // PATCH MULTIPART request (for updates with file uploads)
  Future<ApiResponse> patchMultipart(
    String endpoint, {
    Map<String, String>? fields,
    List<http.MultipartFile>? files,
  }) async {
    await loadTokens();
    
    try {
      final url = ApiEndpoints.getUrl(endpoint);
      _logger.d('MULTIPART PATCH: $url');

      var request = http.MultipartRequest('PATCH', Uri.parse(url));
      
      // Add Headers
      if (_accessToken != null) {
        request.headers['Authorization'] = 'Bearer $_accessToken';
      }
      
      // Add Fields
      if (fields != null) {
        request.fields.addAll(fields);
      }
      
      // Add Files
      if (files != null) {
        request.files.addAll(files);
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 401) {
        if (await _refreshAccessToken()) {
          request = http.MultipartRequest('PATCH', Uri.parse(url));
          if (_accessToken != null) {
            request.headers['Authorization'] = 'Bearer $_accessToken';
          }
          if (fields != null) request.fields.addAll(fields);
          if (files != null) request.files.addAll(files);
          
          streamedResponse = await request.send();
          response = await http.Response.fromStream(streamedResponse);
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return ApiResponse(success: true, data: data);
      } else {
        return ApiResponse(success: false, error: _handleError(response));
      }
    } catch (e) {
      _logger.e('Multipart PATCH Error: $e');
      return ApiResponse(success: false, error: 'Connection error. Please check your internet.');
    }
  }
}

class ApiResponse {
  final bool success;
  final dynamic data;
  final String? error;

  ApiResponse({required this.success, this.data, this.error});
}
