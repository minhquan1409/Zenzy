import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../core/constants/api_endpoints.dart';
import '../core/network/api_client.dart';

class PushService {
  final ApiClient _apiClient;
  String? _currentToken;

  PushService(this._apiClient);

  Future<void> registerDeviceToken() async {
    try {
      final messaging = FirebaseMessaging.instance;
      final token = await messaging.getToken();
      if (token == null) return;

      _currentToken = token;
      final platform = Platform.isIOS ? 'IOS' : 'ANDROID';

      await _apiClient.put(
        ApiEndpoints.deviceTokens,
        data: {
          'token': token,
          'platform': platform,
        },
      );
    } catch (_) {
      // Tránh crash nếu chưa cấu hình Firebase trên máy dev
    }
  }

  Future<void> unregisterDeviceToken() async {
    if (_currentToken == null) return;
    try {
      await _apiClient.delete(
        ApiEndpoints.deviceTokens,
        data: {'token': _currentToken},
      );
      _currentToken = null;
    } catch (_) {}
  }
}