import '../model/notification_model.dart';
import '../model/notification_settings.dart';
import '../service/notification_api_service.dart';

class NotificationRepository {
  final NotificationApiService _apiService;

  NotificationRepository(this._apiService);

  Future<List<NotificationModel>> getNotifications({int limit = 30}) =>
      _apiService.getNotifications(limit: limit);

  Future<void> markAsRead(String id) => _apiService.markAsRead(id);

  Future<void> markAllAsRead() => _apiService.markAllAsRead();

  Future<NotificationSettingsModel> getSettings() => _apiService.getSettings();

  Future<NotificationSettingsModel> updateSetting(String key, bool value) =>
      _apiService.updateSetting(key, value);
}