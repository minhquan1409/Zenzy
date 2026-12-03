import 'package:dio/dio.dart';
import '../constants/api_endpoints.dart';
import '../error/error_mapper.dart';
import '../../services/secure_storage_service.dart';
import 'auth_interceptor.dart';
import 'idempotency_interceptor.dart';

class ApiClient {
  late final Dio dio;

  ApiClient(SecureStorageService storageService) {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.addAll([
      IdempotencyInterceptor(),
      AuthInterceptor(dio, storageService),
    ]);
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await dio.get<T>(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw ErrorMapper.mapDioError(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw ErrorMapper.mapDioError(e);
    }
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await dio.put<T>(path, data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw ErrorMapper.mapDioError(e);
    }
  }

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await dio.patch<T>(path, data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw ErrorMapper.mapDioError(e);
    }
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await dio.delete<T>(path, data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw ErrorMapper.mapDioError(e);
    }
  }
}