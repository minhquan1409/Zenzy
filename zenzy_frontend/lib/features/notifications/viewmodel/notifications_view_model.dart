import 'package:flutter/foundation.dart';
import '../model/notification_model.dart';
import '../model/notification_settings.dart';
import '../repository/notification_repository.dart';

class NotificationsViewModel extends ChangeNotifier {
  final NotificationRepository _repository;

  NotificationsViewModel(this._repository);

  bool _isLoading = false;
  bool _isLoadingSettings = false;
  List<NotificationModel> _notifications = [];
  NotificationSettingsModel _settings = const NotificationSettingsModel();

  bool get isLoading => _isLoading;
  bool get isLoadingSettings => _isLoadingSettings;
  List<NotificationModel> get notifications => _notifications;
  NotificationSettingsModel get settings => _settings;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> loadNotifications() async {
    _isLoading = true;
    notifyListeners();

    try {
      _notifications = await _repository.getNotifications();
    } catch (e) {
      debugPrint('loadNotifications ERROR: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void onIncomingNotification(Map<String, dynamic> payload) {
    final raw = payload['notification'] is Map
        ? Map<String, dynamic>.from(payload['notification'] as Map)
        : payload;
    final item = NotificationModel.fromJson(raw);
    if (item.id.isNotEmpty && _notifications.any((n) => n.id == item.id)) {
      return;
    }
    _notifications.insert(0, item);
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1 && !_notifications[idx].isRead) {
      _notifications[idx] = _notifications[idx].copyWith(isRead: true);
      notifyListeners();
    }
    try {
      await _repository.markAsRead(id);
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    if (unreadCount == 0) return;
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();

    try {
      await _repository.markAllAsRead();
    } catch (_) {}
  }

  Future<void> loadSettings() async {
    _isLoadingSettings = true;
    notifyListeners();

    try {
      _settings = await _repository.getSettings();
    } catch (e) {
      debugPrint('loadSettings ERROR: $e');
    } finally {
      _isLoadingSettings = false;
      notifyListeners();
    }
  }

  Future<bool> toggleSetting(String key, bool value) async {
    final prev = _settings;
    _settings = switch (key) {
      'friend_requests' => _settings.copyWith(friendRequests: value),
      'event_updates' => _settings.copyWith(eventUpdates: value),
      'chat_messages' => _settings.copyWith(chatMessages: value),
      'post_interactions' => _settings.copyWith(postInteractions: value),
      'flash_deals' => _settings.copyWith(flashDeals: value),
      _ => _settings,
    };
    notifyListeners();

    try {
      _settings = await _repository.updateSetting(key, value);
      notifyListeners();
      return true;
    } catch (_) {
      _settings = prev;
      notifyListeners();
      return false;
    }
  }
}