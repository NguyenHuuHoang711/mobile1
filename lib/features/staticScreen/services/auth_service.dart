import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/index.dart';
import 'api_client.dart';

class AuthService {
  final ApiClient _apiClient;

  AuthService(this._apiClient);

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String role = 'traveler',
    String? country,
    String? phone,
  }) async {
    try {
      final response = await _apiClient.post(
        '/auth/signup',
        data: {
          'email': email,
          'password': password,
          'first_name': firstName,
          'last_name': lastName,
          'role': role,
          'country': country,
          'phone': phone,
        },
      );

      final authResponse = AuthResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
      _apiClient.setTokens(authResponse.accessToken, authResponse.refreshToken);
      return authResponse;
    } on DioException catch (e) {
      debugPrint('AuthService.signUp failed: ${_describeDioError(e)}');
      throw _handleError(e);
    }
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.post(
        '/auth/signin',
        data: {'email': email, 'password': password},
      );

      final authResponse = AuthResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
      _apiClient.setTokens(authResponse.accessToken, authResponse.refreshToken);
      return authResponse;
    } on DioException catch (e) {
      debugPrint('AuthService.signIn failed: ${_describeDioError(e)}');
      throw _handleError(e);
    }
  }

  Future<void> logout({required String refreshToken}) async {
    try {
      await _apiClient.post(
        '/auth/logout',
        data: {'refresh_token': refreshToken},
      );
      _apiClient.clearTokens();
    } on DioException catch (e) {
      debugPrint('AuthService.logout failed: ${_describeDioError(e)}');
      throw _handleError(e);
    }
  }

  Future<void> forgotPassword({required String email}) async {
    try {
      await _apiClient.post('/auth/forgot-password', data: {'email': email});
    } on DioException catch (e) {
      debugPrint('AuthService.forgotPassword failed: ${_describeDioError(e)}');
      throw _handleError(e);
    }
  }

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      await _apiClient.post(
        '/auth/reset-password',
        data: {'token': token, 'new_password': newPassword},
      );
    } on DioException catch (e) {
      debugPrint('AuthService.resetPassword failed: ${_describeDioError(e)}');
      throw _handleError(e);
    }
  }

  String _handleError(DioException e) {
    final responseData = e.response?.data;

    if (responseData is Map<String, dynamic>) {
      final error = responseData['error']?.toString();
      final message = responseData['message']?.toString();

      if (error != null && error.isNotEmpty) {
        return error;
      }
      if (message != null && message.isNotEmpty) {
        return message;
      }
    }

    return e.message ?? 'Network error';
  }

  String _describeDioError(DioException e) {
    return 'status=${e.response?.statusCode}, data=${e.response?.data}, message=${e.message}';
  }
}
