class ApiError {
  final String code;
  final String message;
  final DateTime timestamp;

  const ApiError({
    required this.code,
    required this.message,
    required this.timestamp,
  });

  factory ApiError.fromJson(Map<String, dynamic> json) {
    return ApiError(
      code: json['code'] as String? ?? 'UNKNOWN_ERROR',
      message: json['message'] as String? ?? 'Đã xảy ra lỗi không xác định.',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now().toUtc(),
    );
  }
}