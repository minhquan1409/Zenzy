import 'package:flutter/foundation.dart';
import '../model/message_model.dart';
import '../repository/chat_repository.dart';

class ChatRoomViewModel extends ChangeNotifier {
  final ChatRepository _repository;

  ChatRoomViewModel(this._repository);

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isSending = false;
  String? _nextBefore;
  List<MessageModel> _messages = []; // Mới nhất ở index 0 (dùng cho ListView reverse: true)

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isSending => _isSending;
  bool get hasMore => _nextBefore != null && _nextBefore!.isNotEmpty;
  List<MessageModel> get messages => _messages;

  Future<void> loadInitial(String conversationId) async {
    _isLoading = true;
    _messages = [];
    _nextBefore = null;
    notifyListeners();

    try {
      final page = await _repository.getMessages(conversationId, limit: 30);
      _messages = page.items;
      _nextBefore = page.nextBefore;
      await _repository.markAsRead(conversationId);
    } catch (e) {
      debugPrint('loadInitial messages ERROR: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore(String conversationId) async {
    if (_isLoadingMore || !hasMore) return;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final page = await _repository.getMessages(
        conversationId,
        limit: 30,
        before: _nextBefore,
      );
      _messages.addAll(page.items);
      _nextBefore = page.nextBefore;
    } catch (_) {
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<MessageModel?> send(String conversationId, String content) async {
    final text = content.trim();
    if (text.isEmpty || _isSending) return null;

    _isSending = true;
    notifyListeners();

    try {
      final sent = await _repository.sendMessage(conversationId, text);
      appendIncoming(sent);
      return sent;
    } catch (e) {
      debugPrint('sendMessage ERROR: $e');
      return null;
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  void appendIncoming(MessageModel msg) {
    if (_messages.any((m) => m.id == msg.id)) return;
    _messages.insert(0, msg);
    notifyListeners();
  }
}