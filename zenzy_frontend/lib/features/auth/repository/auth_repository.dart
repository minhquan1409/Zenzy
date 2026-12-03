import '../../../services/local_database_service.dart';
import '../../../services/push_service.dart';
import '../../../services/secure_storage_service.dart';
import '../../../services/socket_service.dart';
import '../model/auth_tokens.dart';
import '../model/user_model.dart';
import '../service/auth_api_service.dart';

class AuthRepository {
  final AuthApiService _apiService;
  final SecureStorageService _secureStorage;
  final LocalDatabaseService _localDb;
  final SocketService _socketService;
  final PushService _pushService;

  AuthRepository({
    required AuthApiService apiService,
    required SecureStorageService secureStorage,
    required LocalDatabaseService localDb,
    required SocketService socketService,
    required PushService pushService,
  })  : _apiService = apiService,
        _secureStorage = secureStorage,
        _localDb = localDb,
        _socketService = socketService,
        _pushService = pushService;

  Future<bool> hasSession() async {
    final token = await _secureStorage.getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<SignupCodeSentResult> register({
    required String username,
    required String email,
    required String password,
    required String dateOfBirth,
  }) {
    return _apiService.register(
      username: username,
      email: email,
      password: password,
      dateOfBirth: dateOfBirth,
    );
  }

  Future<SelfUser> verifyRegisterOtp({
    required String email,
    required String code,
  }) async {
    final result = await _apiService.verifyRegisterOtp(
      email: email,
      code: code,
    );
    await _onAuthenticated(result);
    return result.user;
  }

  Future<SignupCodeSentResult> resendRegisterOtp({required String email}) {
    return _apiService.resendRegisterOtp(email: email);
  }

  Future<SelfUser> login({
    required String username,
    required String password,
  }) async {
    final result = await _apiService.login(
      username: username,
      password: password,
    );
    await _onAuthenticated(result);
    return result.user;
  }

  Future<SelfUser> googleSignIn({
    required String idToken,
    String? username,
    String? dateOfBirth,
  }) async {
    final result = await _apiService.googleSignIn(
      idToken: idToken,
      username: username,
      dateOfBirth: dateOfBirth,
    );
    await _onAuthenticated(result);
    return result.user;
  }

  Future<SelfUser> fetchMe() async {
    final user = await _apiService.getMe();
    final token = await _secureStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      _socketService.connect(token);
    }
    return user;
  }

  Future<void> logout() async {
    try {
      await _pushService.unregisterDeviceToken();
      final refreshToken = await _secureStorage.getRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await _apiService.logout(refreshToken);
      }
    } catch (_) {
    } finally {
      _socketService.disconnect();
      await _secureStorage.clearTokens();
      await _localDb.clearCache();
    }
  }

  Future<void> _onAuthenticated(AuthResult result) async {
    await _secureStorage.saveTokens(
      accessToken: result.tokens.accessToken,
      refreshToken: result.tokens.refreshToken,
    );
    _socketService.connect(result.tokens.accessToken);
    await _pushService.registerDeviceToken();
  }
}