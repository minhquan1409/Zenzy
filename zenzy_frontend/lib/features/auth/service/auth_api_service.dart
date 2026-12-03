import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../model/auth_tokens.dart';
import '../model/user_model.dart';

class SignupCodeSentResult {
  final bool verificationRequired;
  final String email;
  final int expiresIn;
  final String? devCode;

  const SignupCodeSentResult({
    required this.verificationRequired,
    required this.email,
    required this.expiresIn,
    this.devCode,
  });

  factory SignupCodeSentResult.fromJson(Map<String, dynamic> json) {
    return SignupCodeSentResult(
      verificationRequired: json['verification_required'] as bool? ?? true,
      email: json['email'] as String? ?? '',
      expiresIn: (json['expires_in'] as num?)?.toInt() ?? 900,
      devCode: json['dev_code'] as String?,
    );
  }
}

class AuthApiService {
  final ApiClient _apiClient;

  AuthApiService(this._apiClient);

  Future<SignupCodeSentResult> register({
    required String username,
    required String email,
    required String password,
    required String dateOfBirth,
  }) async {
    final res = await _apiClient.post(
      ApiEndpoints.register,
      data: {
        'username': username.trim().toLowerCase(),
        'email': email.trim().toLowerCase(),
        'password': password,
        'date_of_birth': dateOfBirth,
      },
    );
    return SignupCodeSentResult.fromJson(res.data ?? const {});
  }

  Future<AuthResult> verifyRegisterOtp({
    required String email,
    required String code,
  }) async {
    final res = await _apiClient.post(
      ApiEndpoints.registerVerify,
      data: {
        'email': email.trim().toLowerCase(),
        'code': code.trim(),
      },
    );
    return AuthResult.fromJson(res.data!);
  }

  Future<SignupCodeSentResult> resendRegisterOtp({
    required String email,
  }) async {
    final res = await _apiClient.post(
      ApiEndpoints.registerResend,
      data: {'email': email.trim().toLowerCase()},
    );
    return SignupCodeSentResult.fromJson(res.data ?? const {});
  }

  Future<AuthResult> login({
    required String username,
    required String password,
  }) async {
    final res = await _apiClient.post(
      ApiEndpoints.login,
      data: {
        'username': username.trim(),
        'password': password,
      },
    );
    return AuthResult.fromJson(res.data!);
  }

  Future<AuthResult> googleSignIn({
    required String idToken,
    String? username,
    String? dateOfBirth,
  }) async {
    final payload = <String, dynamic>{'id_token': idToken};
    if (username != null && username.isNotEmpty) {
      payload['username'] = username.trim().toLowerCase();
    }
    if (dateOfBirth != null && dateOfBirth.isNotEmpty) {
      payload['date_of_birth'] = dateOfBirth;
    }

    final res = await _apiClient.post(
      ApiEndpoints.googleSignIn,
      data: payload,
    );
    return AuthResult.fromJson(res.data!);
  }

  Future<SelfUser> getMe() async {
    final res = await _apiClient.get(ApiEndpoints.me);
    final data = res.data!;
    final profileJson = data['profile'] as Map<String, dynamic>? ?? data;
    return SelfUser.fromJson(profileJson);
  }

  Future<void> logout(String refreshToken) async {
    await _apiClient.post<void>(
      ApiEndpoints.logout,
      data: {'refresh_token': refreshToken},
    );
  }
}