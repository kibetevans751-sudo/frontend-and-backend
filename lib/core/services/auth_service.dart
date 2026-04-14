import '../constants/api_endpoints.dart';
import '../../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  // Register new user
  Future<ApiResponse> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String role,
  }) async {
    return await _apiService.post(
      ApiEndpoints.register,
      body: {
        'email': email,
        'username': email.split('@')[0], // Generate username from email
        'password': password,
        'password_confirm': password, // Backend requires password confirmation
        'first_name': firstName,
        'last_name': lastName,
        'phone_number': phoneNumber,
        'user_type': role, // Backend uses 'user_type' not 'role'
      },
    );
  }

  // Login user
  Future<ApiResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post(
      ApiEndpoints.login,
      body: {
        'email': email,
        'password': password,
      },
    );

    if (response.success && response.data != null) {
      // Backend returns nested structure: {data: {tokens: {access, refresh}}}
      final data = response.data['data'] ?? response.data;
      final tokens = data['tokens'] ?? data;
      
      await _apiService.setTokens(
        access: tokens['access'],
        refresh: tokens['refresh'],
      );
    }

    return response;
  }

  // Logout user
  Future<ApiResponse> logout() async {
    final response = await _apiService.post(ApiEndpoints.logout);
    await _apiService.clearTokens();
    return response;
  }

  // Get current user
  Future<UserModel?> getCurrentUser() async {
    final response = await _apiService.get(ApiEndpoints.currentUser);
    
    if (response.success && response.data != null) {
      // Backend returns nested structure: {data: {user data}}
      final data = response.data['data'] ?? response.data;
      return UserModel.fromJson(data);
    }
    return null;
  }

  // Update user profile
  Future<ApiResponse> updateProfile({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? bio,
    String? businessName,
    String? businessLocation,
  }) async {
    final body = <String, dynamic>{};
    if (firstName != null) body['first_name'] = firstName;
    if (lastName != null) body['last_name'] = lastName;
    if (phoneNumber != null) body['phone_number'] = phoneNumber;
    if (bio != null) body['bio'] = bio;
    if (businessName != null) body['business_name'] = businessName;
    if (businessLocation != null) body['business_location'] = businessLocation;

    return await _apiService.patch(ApiEndpoints.updateProfile, body: body);
  }

  // Change password
  Future<ApiResponse> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    return await _apiService.post(
      ApiEndpoints.changePassword,
      body: {
        'old_password': oldPassword,
        'new_password': newPassword,
      },
    );
  }

  // Request password reset
  Future<ApiResponse> requestPasswordReset(String email) async {
    return await _apiService.post(
      ApiEndpoints.passwordReset,
      body: {'email': email},
    );
  }

  // Check if user is authenticated
  Future<bool> isAuthenticated() async {
    await _apiService.loadTokens();
    return _apiService.isAuthenticated;
  }
}
