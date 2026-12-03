import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../model/notification_model.dart';
import '../model/notification_settings.dart';

class NotificationApiService {
  final ApiClient _apiClient;

  NotificationApiService(this._apiClient);

  Future<List<NotificationModel>> getNotifications({int limit = 30}) async {
    final response = await _apiClient.dio.get<dynamic>(
      ApiEndpoints.notifications,
      queryParameters: {'limit': limit},
    );
    final raw = response.data;

    List<dynamic> list = [];
    if (raw is Map) {
      if (raw['items'] is List) {
        list = raw['items'] as List;
      } else if (raw['data'] is List) {
        list = raw['data'] as List;
      } else if (raw['data'] is Map && raw['data']['items'] is List) {
        list = raw['data']['items'] as List;
      }
    } else if (raw is List) {
      list = raw;
    }

    return list
        .whereType<Map<String, dynamic>>()
        .map(NotificationModel.fromJson)
        .toList();
  }

  Future<void> markAsRead(String id) async {
    await _apiClient.dio.patch(
      ApiEndpoints.notificationById(id),
      data: {'is_read': true},
    );
  }

  Future<void> markAllAsRead() async {
    await _apiClient.dio.post(ApiEndpoints.readAllNotifications);
  }

  Future<NotificationSettingsModel> getSettings() async {
    final response = await _apiClient.dio.get<dynamic>(
      ApiEndpoints.notificationSettings,
    );
    final raw = response.data;
    Map<String, dynamic> map = const {};
    if (raw is Map<String, dynamic>) {
      if (raw['notification_settings'] is Map<String, dynamic>) {
        map = raw['notification_settings'] as Map<String, dynamic>;
      } else if (raw['data'] is Map<String, dynamic>) {
        map = raw['data'] as Map<String, dynamic>;
      } else {
        map = raw;
      }
    }
    return NotificationSettingsModel.fromJson(map);
  }

  Future<NotificationSettingsModel> updateSetting(
    String key,
    bool value,
  ) async {
    final response = await _apiClient.dio.patch<dynamic>(
      ApiEndpoints.notificationSettings,
      data: {key: value},
    );
    final raw = response.data;
    Map<String, dynamic> map = const {};
    if (raw is Map<String, dynamic>) {
      if (raw['notification_settings'] is Map<String, dynamic>) {
        map = raw['notification_settings'] as Map<String, dynamic>;
      } else if (raw['data'] is Map<String, dynamic>) {
        map = raw['data'] as Map<String, dynamic>;
      } else {
        map = raw;
      }
    }
    return NotificationSettingsModel.fromJson(map);
  }
}