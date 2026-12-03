import '../service/report_api_service.dart';

class ReportRepository {
  final ReportApiService _apiService;

  ReportRepository(this._apiService);

  Future<void> submitReport({
    required String targetType,
    required String targetId,
    required String reason,
    String? description,
  }) =>
      _apiService.submitReport(
        targetType: targetType,
        targetId: targetId,
        reason: reason,
        description: description,
      );
}