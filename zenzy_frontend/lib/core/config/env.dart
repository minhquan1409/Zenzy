import '../constants/api_endpoints.dart';

class Env {
  Env._();

  // Luôn dùng server AWS đã deploy
  static String get baseUrl => ApiEndpoints.prodBaseUrl;
  static String get socketUrl => ApiEndpoints.prodSocketUrl;
}