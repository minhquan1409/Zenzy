import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/error/app_exception.dart';
import '../model/user_model.dart';
import '../repository/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId:
        '295741052942-lpifn1k8jdimld69slaqfbl176mhdt4d.apps.googleusercontent.com',
    serverClientId:
        '295741052942-jfis7tjaqgr3acoteaarik99r9jkbl59.apps.googleusercontent.com',
    scopes: ['email', 'profile'],
  );

  AuthViewModel(this._authRepository);

  SelfUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  String? _pendingGoogleIdToken;
  String? _pendingVerificationEmail;
  String? _devOtpHint;

  SelfUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;
  bool get needsGoogleProfileCompletion => _pendingGoogleIdToken != null;
  bool get needsOtpVerification => _pendingVerificationEmail != null;
  bool get needsGoogleOnboarding => _pendingGoogleIdToken != null;
  String? get pendingVerificationEmail => _pendingVerificationEmail;
  String? get devOtpHint => _devOtpHint;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void resetRegistrationStep() {
    _pendingVerificationEmail = null;
    _devOtpHint = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> checkSession() async {
    final hasSession = await _authRepository.hasSession();
    if (!hasSession) return false;

    try {
      _currentUser = await _authRepository.fetchMe();
      notifyListeners();
      return true;
    } catch (_) {
      await _authRepository.logout();
      return false;
    }
  }

  Future<bool> login(String username, String password) async {
    _setLoading(true);
    try {
      _currentUser = await _authRepository.login(
        username: username,
        password: password,
      );
      _setLoading(false);
      return true;
    } on AppException catch (e) {
      _setError(e.message);
      return false;
    } catch (_) {
      _setError('Đăng nhập thất bại. Vui lòng thử lại.');
      return false;
    }
  }

  Future<bool> requestRegisterOtp({
    required String username,
    required String email,
    required String password,
    required String dateOfBirth,
  }) async {
    _setLoading(true);
    try {
      final res = await _authRepository.register(
        username: username,
        email: email,
        password: password,
        dateOfBirth: dateOfBirth,
      );
      _pendingVerificationEmail =
          res.email.isNotEmpty ? res.email : email.trim().toLowerCase();
      _devOtpHint = res.devCode;
      _setLoading(false);
      return true;
    } on AppException catch (e) {
      _setError(e.message);
      return false;
    } catch (_) {
      _setError('Không thể gửi mã xác thực. Vui lòng thử lại.');
      return false;
    }
  }

  Future<bool> verifyRegisterOtp(String code) async {
    if (_pendingVerificationEmail == null) return false;

    _setLoading(true);
    try {
      _currentUser = await _authRepository.verifyRegisterOtp(
        email: _pendingVerificationEmail!,
        code: code,
      );
      _pendingVerificationEmail = null;
      _devOtpHint = null;
      _setLoading(false);
      return true;
    } on AppException catch (e) {
      _setError(e.message);
      return false;
    } catch (_) {
      _setError('Xác thực mã OTP thất bại. Vui lòng kiểm tra lại.');
      return false;
    }
  }

  Future<bool> resendRegisterOtp() async {
    if (_pendingVerificationEmail == null) return false;

    _setLoading(true);
    try {
      final res = await _authRepository.resendRegisterOtp(
        email: _pendingVerificationEmail!,
      );
      _devOtpHint = res.devCode;
      _setLoading(false);
      return true;
    } on AppException catch (e) {
      _setError(e.message);
      return false;
    } catch (_) {
      _setError('Không thể gửi lại mã lúc này.');
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    try {
      await _googleSignIn.signOut();
      final account = await _googleSignIn.signIn();
      if (account == null) {
        _setLoading(false);
        return false;
      }

      final auth = await account.authentication;
      final idToken = auth.idToken;
      if (idToken == null || idToken.isEmpty) {
        _setError('Không lấy được Google ID Token.');
        return false;
      }

      _currentUser = await _authRepository.googleSignIn(idToken: idToken);
      _pendingGoogleIdToken = null;
      _setLoading(false);
      return true;
    } on AppException catch (e) {
      if (e.code == 'PROFILE_REQUIRED') {
        final account = _googleSignIn.currentUser;
        final auth = await account?.authentication;
        _pendingGoogleIdToken = auth?.idToken;
        _setLoading(false);
        return false;
      }
      _setError(e.message);
      return false;
    } catch (_) {
      _setError('Đăng nhập Google gặp sự cố.');
      return false;
    }
  }

  Future<bool> completeGoogleOnboarding({
    required String username,
    required String dateOfBirth,
  }) async {
    if (_pendingGoogleIdToken == null) return false;

    _setLoading(true);
    try {
      _currentUser = await _authRepository.googleSignIn(
        idToken: _pendingGoogleIdToken!,
        username: username,
        dateOfBirth: dateOfBirth,
      );
      _pendingGoogleIdToken = null;
      _setLoading(false);
      return true;
    } on AppException catch (e) {
      _setError(e.message);
      return false;
    } catch (_) {
      _setError('Không thể hoàn tất hồ sơ.');
      return false;
    }
  }

  void enterDevBypass() {
    _currentUser = const SelfUser(
      id: 'dev_user_001',
      username: 'minhquan_dev',
      displayName: 'Quan Minh (Dev)',
      dateOfBirth: '2003-11-14',
    );
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> logout() async {
    _setLoading(true);
    await _authRepository.logout();
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    _currentUser = null;
    _pendingGoogleIdToken = null;
    _pendingVerificationEmail = null;
    _setLoading(false);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    if (value) _errorMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    _isLoading = false;
    _errorMessage = message;
    notifyListeners();
  }
}