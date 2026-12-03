class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? errorMessage;
  final String? errorCode;

  const ApiResponse._({
    required this.success,
    this.data,
    this.errorMessage,
    this.errorCode,
  });

  factory ApiResponse.ok(T data) => ApiResponse._(success: true, data: data);

  factory ApiResponse.fail(String message, {String? code}) =>
      ApiResponse._(success: false, errorMessage: message, errorCode: code);
}