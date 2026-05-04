import 'package:dio/dio.dart';
import '../models/index.dart';
import 'api_client.dart';

class TourService {
  final ApiClient _apiClient;

  TourService(this._apiClient);

  Future<List<Tour>> getTours({
    bool? featured,
    String? q,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _apiClient.get(
        '/tours',
        queryParameters: {
          'featured': featured,
          'q': q,
          'page': page,
          'limit': limit,
        },
      );

      final tours = (response.data['data'] as List)
          .map((t) => Tour.fromJson(t as Map<String, dynamic>))
          .toList();
      return tours;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Tour> getTourById(String tourId) async {
    try {
      final response = await _apiClient.get('/tours/$tourId');
      final data = response.data['data'] as Map<String, dynamic>;
      return Tour.fromJson(data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> bookTour(String tourId) async {
    try {
      final response = await _apiClient.post('/tours/$tourId/book', data: {});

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
