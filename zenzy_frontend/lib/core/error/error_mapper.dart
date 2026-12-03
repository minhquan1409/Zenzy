import 'package:dio/dio.dart';
import 'app_exception.dart';

class ErrorMapper {
  static AppException mapDioError(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return AppException(
        code: 'NETWORK_ERROR',
        message: 'Không có kết nối mạng. Vui lòng kiểm tra Wi-Fi hoặc 4G.',
      );
    }

    final response = error.response;
    if (response != null && response.data is Map<String, dynamic>) {
      return AppException.fromJson(
        response.data as Map<String, dynamic>,
        statusCode: response.statusCode,
      );
    }

    return AppException(
      code: 'SERVER_ERROR',
      message: 'Lỗi kết nối máy chủ (${response?.statusCode ?? 'Unknown'}).',
      statusCode: response?.statusCode,
    );
  }
}