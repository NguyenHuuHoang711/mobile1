import 'package:dio/dio.dart';
import '../models/index.dart';
import 'api_client.dart';

class NotificationService {
  final ApiClient _apiClient;

  NotificationService(this._apiClient);

  Future<List<Notification>> getNotifications({
    bool? isRead,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _apiClient.get(
        '/notifications',
        queryParameters: {'is_read': isRead, 'page': page, 'limit': limit},
      );

      final notifications = (response.data['data'] as List)
          .map((n) => Notification.fromJson(n as Map<String, dynamic>))
          .toList();
      return notifications;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> markAsRead(List<String> notificationIds) async {
    try {
      await _apiClient.post(
        '/notifications/mark_read',
        data: {'ids': notificationIds},
      );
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
