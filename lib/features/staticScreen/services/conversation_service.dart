import 'package:dio/dio.dart';
import '../models/index.dart';
import 'api_client.dart';

class ConversationService {
  final ApiClient _apiClient;

  ConversationService(this._apiClient);

  Future<Conversation> createConversation({
    required String type,
    required List<String> memberIds,
    String? title,
  }) async {
    try {
      final response = await _apiClient.post(
        '/conversations',
        data: {'type': type, 'member_ids': memberIds, 'title': title},
      );

      final data = response.data['data'] as Map<String, dynamic>;
      return Conversation.fromJson(data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Conversation>> getConversations() async {
    try {
      final response = await _apiClient.get('/conversations');

      final conversations = (response.data['data'] as List)
          .map((c) => Conversation.fromJson(c as Map<String, dynamic>))
          .toList();
      return conversations;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Message>> getMessages(
    String conversationId, {
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final response = await _apiClient.get(
        '/conversations/$conversationId/messages',
        queryParameters: {'limit': limit, 'offset': offset},
      );

      final messages = (response.data['data'] as List)
          .map((m) => Message.fromJson(m as Map<String, dynamic>))
          .toList();
      return messages;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Message> sendMessage({
    required String conversationId,
    required String content,
    String contentType = 'text',
    Map<String, dynamic>? attachments,
  }) async {
    try {
      final response = await _apiClient.post(
        '/conversations/$conversationId/messages',
        data: {
          'content': content,
          'content_type': contentType,
          'attachments': attachments,
        },
      );

      final data = response.data['data'] as Map<String, dynamic>;
      return Message.fromJson(data);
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
