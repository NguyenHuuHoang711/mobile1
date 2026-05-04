import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static const String baseUrl = 'http://localhost:5000/api/v1';

  late Dio _dio;
  final SharedPreferences _prefs;

  ApiClient(this._prefs) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
      ),
    );

    // Add interceptor for token attachment
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = _prefs.getString('access_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          debugPrint(
            'ApiClient error: status=${error.response?.statusCode}, path=${error.requestOptions.path}, data=${error.response?.data}',
          );
          // Handle token refresh on 401
          if (error.response?.statusCode == 401) {
            final refreshToken = _prefs.getString('refresh_token');
            if (refreshToken != null) {
              try {
                final response = await refreshAccessToken(refreshToken);
                if (response != null) {
                  // Retry original request
                  return handler.resolve(await _retry(error.requestOptions));
                }
              } catch (e) {
                debugPrint('ApiClient refresh token failed: $e');
                // Token refresh failed, logout user
              }
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get(path, queryParameters: queryParameters);
    } catch (e) {
      rethrow;
    }
  }

  Future<Response<dynamic>> post(String path, {required dynamic data}) async {
    try {
      return await _dio.post(path, data: data);
    } catch (e) {
      rethrow;
    }
  }

  Future<Response<dynamic>> patch(String path, {required dynamic data}) async {
    try {
      return await _dio.patch(path, data: data);
    } catch (e) {
      rethrow;
    }
  }

  Future<Response<dynamic>> delete(String path) async {
    try {
      return await _dio.delete(path);
    } catch (e) {
      rethrow;
    }
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    final options = Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );
    return _dio.request<dynamic>(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }

  Future<String?> refreshAccessToken(String refreshToken) async {
    try {
      final response = await _dio.post(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      final newAccessToken = response.data['access_token'] as String;
      await _prefs.setString('access_token', newAccessToken);
      return newAccessToken;
    } catch (e) {
      debugPrint('ApiClient.refreshAccessToken error: $e');
      return null;
    }
  }

  void setTokens(String accessToken, String refreshToken) {
    _prefs.setString('access_token', accessToken);
    _prefs.setString('refresh_token', refreshToken);
  }

  void clearTokens() {
    _prefs.remove('access_token');
    _prefs.remove('refresh_token');
  }

  String? getAccessToken() => _prefs.getString('access_token');
}
