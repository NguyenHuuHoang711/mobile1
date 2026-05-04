import 'package:dio/dio.dart';
import 'api_client.dart';

class SearchService {
  final ApiClient _apiClient;

  SearchService(this._apiClient);

  Future<Map<String, dynamic>> search({
    required String query,
    String? type,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _apiClient.get(
        '/search',
        queryParameters: {
          'q': query,
          'type': type,
          'page': page,
          'limit': limit,
        },
      );

      return response.data as Map<String, dynamic>;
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
