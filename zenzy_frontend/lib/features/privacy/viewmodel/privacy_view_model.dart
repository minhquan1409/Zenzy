import 'package:flutter/foundation.dart';
import '../../../core/error/app_exception.dart';
import '../../../services/background_location_service.dart';
import '../../auth/model/user_model.dart';
import '../repository/privacy_repository.dart';

class PrivacyViewModel extends ChangeNotifier {
  final PrivacyRepository _repository;
  final BackgroundLocationService _bgLocationService;

  PrivacyViewModel(this._repository, this._bgLocationService);

  PrivacySettings _settings = const PrivacySettings();
  bool _isLoading = false;
  String? _errorMessage;

  PrivacySettings get settings => _settings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isGhostMode => _settings.ghostMode;

  Future<void> loadSettings() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _settings = await _repository.fetchPrivacy();
      _syncTrackingState();
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Không thể tải cài đặt quyền riêng tư.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleGhostMode(bool enabled) async {
    return _update(
      ghostMode: enabled,
      sharingEnabled: !enabled,
    );
  }

  Future<bool> setAudience(String audience) async {
    return _update(audience: audience);
  }

  Future<bool> togglePrecise(bool precise) async {
    return _update(precise: precise);
  }

  Future<bool> updateHiddenFrom(List<String> userIds) async {
    return _update(hiddenFrom: userIds);
  }

  Future<bool> _update({
    bool? ghostMode,
    bool? sharingEnabled,
    String? audience,
    bool? precise,
    List<String>? hiddenFrom,
    bool? discoverable,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _settings = await _repository.updatePrivacy(
        ghostMode: ghostMode,
        sharingEnabled: sharingEnabled,
        audience: audience,
        precise: precise,
        hiddenFrom: hiddenFrom,
        discoverable: discoverable,
      );
      _syncTrackingState();
      _isLoading = false;
      notifyListeners();
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Cập nhật thất bại. Vui lòng thử lại.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void _syncTrackingState() {
    if (_settings.ghostMode || !_settings.sharingEnabled) {
      _bgLocationService.stopTracking();
    } else {
      _bgLocationService.startTracking();
    }
  }
}