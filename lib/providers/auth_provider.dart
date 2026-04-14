import 'package:flutter/foundation.dart';
import '../core/services/auth_service.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  bool get isSeller => _user?.isSeller ?? false;
  bool get isBuyer => _user?.isBuyer ?? false;

  // Register
  Future<bool> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String role,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      print('🔵 Starting registration for: $email, role: $role');

      final response = await _authService.register(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
        role: role,
      );

      print('🔵 Registration response - Success: ${response.success}, Error: ${response.error}');

      if (response.success) {
        print('🔵 Registration successful, auto-logging in...');
        // Auto-login after registration
        final loginSuccess = await login(email: email, password: password);
        print('🔵 Auto-login result: $loginSuccess');
        return loginSuccess;
      } else {
        _error = response.error ?? 'Registration failed';
        _isLoading = false;
        notifyListeners();
        print('🔴 Registration failed: $_error');
        return false;
      }
    } catch (e) {
      _error = 'Registration error: $e';
      _isLoading = false;
      notifyListeners();
      print('🔴 Registration exception: $e');
      return false;
    }
  }

  // Login
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      print('🔵 Starting login for: $email');

      final response = await _authService.login(email: email, password: password);

      print('🔵 Login response - Success: ${response.success}, Error: ${response.error}');

      if (response.success) {
        print('🔵 Login successful, fetching user data...');
        // Fetch user data
        await loadUser();
        print('🔵 User loaded - Role: ${_user?.role}, isSeller: $isSeller, isBuyer: $isBuyer');
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _isLoading = false;
        _error = response.error ?? 'Login failed';
        notifyListeners();
        print('🔴 Login failed: $_error');
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _error = 'Login error: $e';
      notifyListeners();
      print('🔴 Login exception: $e');
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  // Load current user
  Future<void> loadUser() async {
    try {
      _isLoading = true;
      notifyListeners();

      print('🔵 Loading user data...');
      _user = await _authService.getCurrentUser();
      
      if (_user != null) {
        print('🔵 User loaded successfully: ${_user!.email}, Role: ${_user!.role}');
      } else {
        print('🔴 User data is null');
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('🔴 Error loading user: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update profile
  Future<bool> updateProfile({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? bio,
    String? businessName,
    String? businessLocation,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final response = await _authService.updateProfile(
      firstName: firstName,
      lastName: lastName,
      phoneNumber: phoneNumber,
      bio: bio,
      businessName: businessName,
      businessLocation: businessLocation,
    );

    if (response.success) {
      await loadUser();
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _isLoading = false;
      _error = response.error;
      notifyListeners();
      return false;
    }
  }

  // Change password
  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final response = await _authService.changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
    );

    _isLoading = false;

    if (response.success) {
      notifyListeners();
      return true;
    } else {
      _error = response.error;
      notifyListeners();
      return false;
    }
  }

  // Forgot password
  Future<bool> forgotPassword(String email) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      print('🔵 Requesting password reset for: $email');

      final response = await _authService.requestPasswordReset(email);

      print('🔵 Password reset response - Success: ${response.success}, Error: ${response.error}');

      _isLoading = false;
      if (response.success) {
        notifyListeners();
        return true;
      } else {
        _error = response.error ?? 'Request failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _error = 'Reset error: $e';
      notifyListeners();
      return false;
    }
  }

  // Check authentication status
  Future<bool> checkAuth() async {
    final isAuth = await _authService.isAuthenticated();
    if (isAuth) {
      await loadUser();
    }
    return isAuth;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
