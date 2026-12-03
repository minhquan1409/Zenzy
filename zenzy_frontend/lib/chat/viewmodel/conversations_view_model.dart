import 'package:flutter/foundation.dart';
import '../model/conversation_model.dart';
import '../model/message_model.dart';
import '../repository/chat_repository.dart';

class ConversationsViewModel extends ChangeNotifier {
  final ChatRepository _repository;

  ConversationsViewModel(this._repository);

  bool _isLoading = false;
  List<ConversationModel> _conversations = [];
  String? _selectedFilter; // null = All, 'DIRECT', 'GROUP', 'EVENT'

  bool get isLoading => _isLoading;
  List<ConversationModel> get conversations => _conversations;
  String? get selectedFilter => _selectedFilter;

  int get totalUnread =>
      _conversations.fold(0, (sum, c) => sum + c.unreadCount);

  Future<void> loadConversations({String? type}) async {
    _selectedFilter = type;
    _isLoading = true;
    notifyListeners();

    try {
      _conversations = await _repository.getConversations(type: type);
    } catch (e) {
      debugPrint('loadConversations ERROR: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ConversationModel?> startDirectChat(String friendUserId) async {
    try {
      final conv = await _repository.startDirectChat(friendUserId);
      final idx = _conversations.indexWhere((c) => c.id == conv.id);
      if (idx == -1) {
        _conversations.insert(0, conv);
      } else {
        _conversations[idx] = conv;
      }
      notifyListeners();
      return conv;
    } catch (e) {
      debugPrint('startDirectChat ERROR: $e');
      return null;
    }
  }

  Future<ConversationModel?> createGroupChat({
    required String name,
    required List<String> memberIds,
  }) async {
    try {
      final conv = await _repository.createGroupChat(
        name: name,
        memberIds: memberIds,
      );
      _conversations.insert(0, conv);
      notifyListeners();
      return conv;
    } catch (e) {
      debugPrint('createGroupChat ERROR: $e');
      return null;
    }
  }

  void onIncomingMessage(MessageModel msg, {bool isCurrentRoom = false}) {
    final idx = _conversations.indexWhere((c) => c.id == msg.conversationId);
    if (idx == -1) {
      loadConversations(type: _selectedFilter);
      return;
    }
    final current = _conversations[idx];
    final updated = current.copyWith(
      lastMessage: msg,
      unreadCount: isCurrentRoom ? 0 : current.unreadCount + 1,
      updatedAt: msg.createdAt,
    );
    _conversations.removeAt(idx);
    _conversations.insert(0, updated);
    notifyListeners();
  }

  Future<void> markReadLocalAndRemote(String conversationId) async {
    final idx = _conversations.indexWhere((c) => c.id == conversationId);
    if (idx != -1 && _conversations[idx].unreadCount > 0) {
      _conversations[idx] = _conversations[idx].copyWith(unreadCount: 0);
      notifyListeners();
    }
    try {
      await _repository.markAsRead(conversationId);
    } catch (_) {}
  }

  Future<void> toggleMute(String conversationId) async {
    final idx = _conversations.indexWhere((c) => c.id == conversationId);
    if (idx == -1) return;
    final nextMuted = !_conversations[idx].muted;
    try {
      await _repository.setMuted(conversationId, nextMuted);
      _conversations[idx] = _conversations[idx].copyWith(muted: nextMuted);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> hideConversation(String conversationId) async {
    try {
      await _repository.hideConversation(conversationId);
      _conversations.removeWhere((c) => c.id == conversationId);
      notifyListeners();
    } catch (_) {}
  }
}