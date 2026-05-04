import 'package:dio/dio.dart';
import '../models/index.dart';
import 'api_client.dart';

class UserService {
  final ApiClient _apiClient;

  UserService(this._apiClient);

  Future<User> getCurrentUser() async {
    try {
      final response = await _apiClient.get('/users/me');
      final data = response.data['data'] as Map<String, dynamic>;
      return User.fromJson(data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<User> getUserById(String userId) async {
    try {
      final response = await _apiClient.get('/users/$userId');
      final data = response.data['data'] as Map<String, dynamic>;
      return User.fromJson(data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<User> updateProfile({
    required String firstName,
    required String? lastName,
    required String? bio,
    required String? avatarUrl,
  }) async {
    try {
      final response = await _apiClient.patch(
        '/users/me',
        data: {
          'first_name': firstName,
          'last_name': lastName,
          'bio': bio,
          'avatar_url': avatarUrl,
        },
      );

      final data = response.data['data'] as Map<String, dynamic>;
      return User.fromJson(data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<User>> searchUsers({
    String? query,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _apiClient.get(
        '/users',
        queryParameters: {'query': query, 'page': page, 'limit': limit},
      );

      final users = (response.data['data'] as List)
          .map((u) => User.fromJson(u as Map<String, dynamic>))
          .toList();
      return users;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      final error = e.response?.data['error'] as String?;
      return error ?? 'An error occurred';
    }
    return e.message ?? 'Network error';
  }
}
