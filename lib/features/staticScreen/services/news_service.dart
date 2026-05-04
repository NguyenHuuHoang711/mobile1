import 'package:dio/dio.dart';
import '../models/index.dart';
import 'api_client.dart';

class NewsService {
  final ApiClient _apiClient;

  NewsService(this._apiClient);

  Future<List<News>> getNews({
    int page = 1,
    int limit = 10,
    String? tag,
  }) async {
    try {
      final response = await _apiClient.get(
        '/news',
        queryParameters: {'page': page, 'limit': limit, 'tag': tag},
      );

      final news = (response.data['data'] as List)
          .map((n) => News.fromJson(n as Map<String, dynamic>))
          .toList();
      return news;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<News> getNewsById(String newsId) async {
    try {
      final response = await _apiClient.get('/news/$newsId');
      final data = response.data['data'] as Map<String, dynamic>;
      return News.fromJson(data);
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
