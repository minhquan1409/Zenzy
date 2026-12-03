import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../model/conversation_model.dart';
import '../model/message_model.dart';

class MessagesPage {
  final List<MessageModel> items;
  final String? nextBefore;

  const MessagesPage({required this.items, this.nextBefore});
}

class ChatApiService {
  final ApiClient _apiClient;

  ChatApiService(this._apiClient);

  Future<List<ConversationModel>> getConversations({String? type}) async {
    final response = await _apiClient.dio.get<dynamic>(
      ApiEndpoints.conversations,
      queryParameters: {
        if (type != null && type.isNotEmpty) 'type': type,
      },
    );
    final raw = response.data;
    final list = (raw is Map ? (raw['items'] ?? raw['data'] ?? []) : const [])
        as List<dynamic>;
    return list
        .whereType<Map<String, dynamic>>()
        .map(ConversationModel.fromJson)
        .toList();
  }

  Future<ConversationModel> createConversation({
    required String type, // 'DIRECT' | 'GROUP'
    required List<String> memberIds,
    String? name,
  }) async {
    final response = await _apiClient.dio.post<dynamic>(
      ApiEndpoints.conversations,
      data: {
        'type': type,
        'member_ids': memberIds,
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      },
    );
    final raw = response.data as Map<String, dynamic>;
    final map =
        raw['data'] is Map<String, dynamic> ? raw['data'] as Map<String, dynamic> : raw;
    return ConversationModel.fromJson(map);
  }

  Future<MessagesPage> getMessages(
    String conversationId, {
    int limit = 30,
    String? before,
  }) async {
    final response = await _apiClient.dio.get<dynamic>(
      ApiEndpoints.conversationMessages(conversationId),
      queryParameters: {
        'limit': limit,
        if (before != null && before.isNotEmpty) 'before': before,
      },
    );
    final raw = response.data as Map<String, dynamic>;
    final list = (raw['items'] ?? raw['data'] ?? []) as List<dynamic>;
    return MessagesPage(
      items: list
          .whereType<Map<String, dynamic>>()
          .map(MessageModel.fromJson)
          .toList(),
      nextBefore: raw['next_before']?.toString(),
    );
  }

  Future<MessageModel> sendMessage(
    String conversationId,
    String content,
  ) async {
    final response = await _apiClient.dio.post<dynamic>(
      ApiEndpoints.conversationMessages(conversationId),
      data: {'content': content.trim()},
    );
    final raw = response.data as Map<String, dynamic>;
    final map =
        raw['data'] is Map<String, dynamic> ? raw['data'] as Map<String, dynamic> : raw;
    return MessageModel.fromJson(map);
  }

  Future<void> markAsRead(String conversationId) async {
    await _apiClient.dio.post(ApiEndpoints.markConversationRead(conversationId));
  }

  Future<void> setMuted(String conversationId, bool muted) async {
    await _apiClient.dio.patch(
      ApiEndpoints.conversationById(conversationId),
      data: {'muted': muted},
    );
  }

  Future<void> hideConversation(String conversationId) async {
    await _apiClient.dio.delete(ApiEndpoints.conversationById(conversationId));
  }
}