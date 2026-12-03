import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import 'local_database_service.dart';
import 'pending_action.dart';

class OutboxService {
  final LocalDatabaseService _localDb;
  final ApiClient _apiClient;
  bool _isFlushing = false;

  OutboxService(this._localDb, this._apiClient);

  Future<void> enqueue(PendingAction action) async {
    await _localDb.outboxBox.put(action.id, action.toRawJson());
  }

  Future<void> flushQueue() async {
    if (_isFlushing || _localDb.outboxBox.isEmpty) return;
    _isFlushing = true;

    try {
      final keys = _localDb.outboxBox.keys.toList();
      for (final key in keys) {
        final raw = _localDb.outboxBox.get(key);
        if (raw == null) continue;

        final action = PendingAction.fromRawJson(raw);
        final options = Options(headers: {'Idempotency-Key': action.id});

        if (action.method == 'POST') {
          await _apiClient.post(action.endpoint, data: action.payload, options: options);
        } else if (action.method == 'PUT') {
          await _apiClient.put(action.endpoint, data: action.payload);
        } else if (action.method == 'PATCH') {
          await _apiClient.patch(action.endpoint, data: action.payload);
        }

        // Gửi thành công thì xóa khỏi hàng đợi
        await _localDb.outboxBox.delete(key);
      }
    } catch (_) {
      // Vẫn rớt mạng -> giữ nguyên trong hàng đợi để thử lại lần sau
    } finally {
      _isFlushing = false;
    }
  }
}