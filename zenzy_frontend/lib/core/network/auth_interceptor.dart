import 'package:dio/dio.dart';
import '../constants/api_endpoints.dart';
import '../../services/secure_storage_service.dart';

// Tự động gắn Bearer Token và xoay vòng Refresh Token khi gặp lỗi 401 (NFR-08)
class AuthInterceptor extends QueuedInterceptor {
  final Dio _dio;
  final SecureStorageService _storage;

  AuthInterceptor(this._dio, this._storage);

  static const _publicPaths = [
    ApiEndpoints.health,
    ApiEndpoints.register,
    ApiEndpoints.login,
    ApiEndpoints.googleSignIn,
    ApiEndpoints.refreshToken,
  ];

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_publicPaths.any((path) => options.path.endsWith(path))) {
      return handler.next(options);
    }

    final accessToken = await _storage.getAccessToken();
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 &&
        !err.requestOptions.path.endsWith(ApiEndpoints.refreshToken) &&
        !err.requestOptions.path.endsWith(ApiEndpoints.login)) {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        return handler.next(err);
      }

      try {
        // Dùng một instance Dio sạch để gọi /auth/refresh tránh vòng lặp vô tận
        final refreshDio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl));
        final response = await refreshDio.post(
          ApiEndpoints.refreshToken,
          data: {'refresh_token': refreshToken},
        );

        final newAccessToken = response.data['access_token'] as String;
        final newRefreshToken = response.data['refresh_token'] as String;

        await _storage.saveTokens(
          accessToken: newAccessToken,
          refreshToken: newRefreshToken,
        );

        // Thử lại request ban đầu với token mới
        final retryOptions = err.requestOptions;
        retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';
        final retryResponse = await _dio.fetch(retryOptions);
        return handler.resolve(retryResponse);
      } catch (_) {
        await _storage.clearTokens();
        return handler.next(err);
      }
    }
    return handler.next(err);
  }
}