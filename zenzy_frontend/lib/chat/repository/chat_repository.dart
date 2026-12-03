import '../model/conversation_model.dart';
import '../model/message_model.dart';
import '../service/chat_api_service.dart';

class ChatRepository {
  final ChatApiService _apiService;

  ChatRepository(this._apiService);

  Future<List<ConversationModel>> getConversations({String? type}) =>
      _apiService.getConversations(type: type);

  Future<ConversationModel> startDirectChat(String friendUserId) =>
      _apiService.createConversation(
        type: 'DIRECT',
        memberIds: [friendUserId],
      );

  Future<ConversationModel> createGroupChat({
    required String name,
    required List<String> memberIds,
  }) =>
      _apiService.createConversation(
        type: 'GROUP',
        memberIds: memberIds,
        name: name,
      );

  Future<MessagesPage> getMessages(
    String conversationId, {
    int limit = 30,
    String? before,
  }) =>
      _apiService.getMessages(conversationId, limit: limit, before: before);

  Future<MessageModel> sendMessage(String conversationId, String content) =>
      _apiService.sendMessage(conversationId, content);

  Future<void> markAsRead(String conversationId) =>
      _apiService.markAsRead(conversationId);

  Future<void> setMuted(String conversationId, bool muted) =>
      _apiService.setMuted(conversationId, muted);

  Future<void> hideConversation(String conversationId) =>
      _apiService.hideConversation(conversationId);
}