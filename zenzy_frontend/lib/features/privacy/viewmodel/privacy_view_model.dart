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

  Future<bool> toggleGhostMode(bool enabled) {
    return _update(
      ghostMode: enabled,
      sharingEnabled: !enabled,
    );
  }

  Future<bool> toggleSharingEnabled(bool enabled) {
    return _update(
      sharingEnabled: enabled,
      ghostMode: !enabled,
    );
  }

  Future<bool> setAudience(String audience) {
    return _update(audience: audience);
  }

  Future<bool> setShareDurationHours(int? hours) {
    if (hours == null) {
      return _update(clearShareUntil: true);
    }
    return _update(
      shareUntil: DateTime.now().add(Duration(hours: hours)),
    );
  }

  Future<bool> togglePrecise(bool precise) {
    return _update(precise: precise);
  }

  Future<bool> toggleDiscoverable(bool discoverable) {
    return _update(discoverable: discoverable);
  }

  Future<bool> updateHiddenFrom(List<String> userIds) {
    return _update(hiddenFrom: userIds);
  }

  Future<bool> _update({
    bool? ghostMode,
    bool? sharingEnabled,
    String? audience,
    DateTime? shareUntil,
    bool clearShareUntil = false,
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
        shareUntil: shareUntil,
        clearShareUntil: clearShareUntil,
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