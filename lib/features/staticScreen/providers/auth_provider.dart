import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/index.dart';
import '../services/index.dart';

class AuthProvider extends ChangeNotifier {
  late AuthService _authService;
  late UserService _userService;

  String? _accessToken;
  String? _refreshToken;
  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this._authService, this._userService);

  static Future<AuthProvider> create(
    AuthService authService,
    UserService userService,
  ) async {
    final provider = AuthProvider(authService, userService);
    await provider._loadStoredTokens();
    return provider;
  }

  Future<void> _loadStoredTokens() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = prefs.getString('access_token');
    _refreshToken = prefs.getString('refresh_token');

    if (_accessToken != null) {
      try {
        _currentUser = await _userService.getCurrentUser();
        notifyListeners();
      } catch (e) {
        await _clearStoredTokens();
      }
    }
  }

  Future<void> _persistTokens(String? accessToken, String? refreshToken) async {
    final prefs = await SharedPreferences.getInstance();

    if (accessToken != null) {
      await prefs.setString('access_token', accessToken);
    }
    if (refreshToken != null) {
      await prefs.setString('refresh_token', refreshToken);
    }
  }

  Future<void> _clearStoredTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    _accessToken = null;
    _refreshToken = null;
  }

  // Getters
  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _accessToken != null && _currentUser != null;

  // Sign Up
  Future<bool> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? country,
    String? phone,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.signUp(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        country: country,
        phone: phone,
      );

      _accessToken = response.accessToken;
      _refreshToken = response.refreshToken;
      _currentUser = response.user;
      await _persistTokens(_accessToken, _refreshToken);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('AuthProvider.signUp error: $e');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Sign In
  Future<bool> signIn({required String email, required String password}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.signIn(
        email: email,
        password: password,
      );

      _accessToken = response.accessToken;
      _refreshToken = response.refreshToken;
      _currentUser = response.user;
      await _persistTokens(_accessToken, _refreshToken);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('AuthProvider.signIn error: $e');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    if (_refreshToken != null) {
      try {
        await _authService.logout(refreshToken: _refreshToken!);
      } catch (e) {
        // Error during logout, but still clear local state
      }
    }

    _accessToken = null;
    _refreshToken = null;
    _currentUser = null;
    _error = null;
    await _clearStoredTokens();
    notifyListeners();
  }

  // Forgot Password
  Future<bool> forgotPassword({required String email}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.forgotPassword(email: email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('AuthProvider.forgotPassword error: $e');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Reset Password
  Future<bool> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.resetPassword(token: token, newPassword: newPassword);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('AuthProvider.resetPassword error: $e');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
