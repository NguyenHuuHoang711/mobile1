import 'package:dio/dio.dart';
import '../models/index.dart';
import 'api_client.dart';

class GuideService {
  final ApiClient _apiClient;

  GuideService(this._apiClient);

  Future<List<Guide>> getGuides({
    String? location,
    double? minRating,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _apiClient.get(
        '/guides',
        queryParameters: {
          'location': location,
          'min_rating': minRating,
          'page': page,
          'limit': limit,
        },
      );

      final guides = (response.data['data'] as List)
          .map((g) => Guide.fromJson(g as Map<String, dynamic>))
          .toList();
      return guides;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Guide> getGuideById(String guideId) async {
    try {
      final response = await _apiClient.get('/guides/$guideId');
      final data = response.data['data'] as Map<String, dynamic>;
      return Guide.fromJson(data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> chooseGuide(String guideId) async {
    try {
      await _apiClient.post('/guides/$guideId/choose', data: {});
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
