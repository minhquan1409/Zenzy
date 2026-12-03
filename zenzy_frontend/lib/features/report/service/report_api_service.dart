import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';

class ReportApiService {
  final ApiClient _apiClient;
  final Uuid _uuid = const Uuid();

  ReportApiService(this._apiClient);

  Future<void> submitReport({
    required String targetType, // 'USER' | 'EVENT' | 'POST' | 'SHOP' | 'COMMENT'
    required String targetId,
    required String reason, // 'SPAM' | 'HARASSMENT' | 'INAPPROPRIATE' | 'SCAM' | 'FAKE_INFO' | 'OTHER'
    String? description,
  }) async {
    final trimmedDesc = description?.trim();
    await _apiClient.dio.post<dynamic>(
      ApiEndpoints.reports,
      options: Options(headers: {'Idempotency-Key': _uuid.v4()}),
      data: {
        'target_type': targetType,
        'target_id': targetId,
        'reason': reason,
        if (trimmedDesc != null && trimmedDesc.isNotEmpty)
          'description': trimmedDesc,
      },
    );
  }
}