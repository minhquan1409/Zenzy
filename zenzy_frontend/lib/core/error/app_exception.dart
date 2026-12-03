class AppException implements Exception {
  final String code;
  final String message;
  final int? statusCode;
  final DateTime timestamp;

  AppException({
    required this.code,
    required this.message,
    this.statusCode,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now().toUtc();

  // Khớp với định dạng lỗi chuẩn { code, message, timestamp } từ openapi.yaml
  factory AppException.fromJson(Map<String, dynamic> json, {int? statusCode}) {
    return AppException(
      code: json['code'] as String? ?? 'UNKNOWN_ERROR',
      message: json['message'] as String? ?? 'Đã có lỗi xảy ra.',
      statusCode: statusCode,
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'] as String) ?? DateTime.now().toUtc()
          : DateTime.now().toUtc(),
    );
  }

  @override
  String toString() => 'AppException($statusCode - $code): $message';
}