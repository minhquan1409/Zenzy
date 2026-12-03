import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

// Tự động gắn Idempotency-Key (UUID) cho các hành động tạo dữ liệu để chống trùng lặp khi retry (NFR-06)
class IdempotencyInterceptor extends Interceptor {
  final _uuid = const Uuid();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final isWriteMethod = options.method == 'POST' || options.method == 'PUT';
    if (isWriteMethod && !options.headers.containsKey('Idempotency-Key')) {
      options.headers['Idempotency-Key'] = _uuid.v4();
    }
    handler.next(options);
  }
}