import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../core/constants/api_endpoints.dart';
import '../core/constants/app_constants.dart';
import '../core/network/api_client.dart';
import '../core/utils/geo_utils.dart';
import 'location_service.dart';
import 'preferences_service.dart';

class BackgroundLocationService {
  final LocationService _locationService;
  final PreferencesService _prefs;
  final ApiClient _apiClient;

  Timer? _timer;
  Position? _lastSentPosition;
  bool _isRunning = false;

  BackgroundLocationService(
    this._locationService,
    this._prefs,
    this._apiClient,
  );

  void startTracking() {
    if (_isRunning) return;
    _isRunning = true;
    _scheduleNext(AppConstants.movingLocationIntervalSeconds);
  }

  void stopTracking() {
    _isRunning = false;
    _timer?.cancel();
    _timer = null;
  }

  void _scheduleNext(int seconds) {
    _timer?.cancel();
    if (!_isRunning) return;
    _timer = Timer(Duration(seconds: seconds), _tick);
  }

  Future<void> _tick() async {
    // Dừng hoàn toàn nếu bật Ghost Mode hoặc tắt chia sẻ (UC-07, Mục 3.2)
    if (_prefs.ghostMode || !_prefs.sharingEnabled) {
      stopTracking();
      return;
    }

    final current = await _locationService.getCurrentPosition();
    if (current == null) {
      _scheduleNext(AppConstants.stationaryLocationIntervalSeconds);
      return;
    }

    bool isMoving = true;
    if (_lastSentPosition != null) {
      final movedMeters = GeoUtils.distanceInMeters(
        _lastSentPosition!.latitude,
        _lastSentPosition!.longitude,
        current.latitude,
        current.longitude,
      );
      // Di chuyển dưới 15m coi như đang đứng yên -> giãn chu kỳ thành 2 phút (tiết kiệm pin)
      isMoving = movedMeters >= 15.0;
    }

    try {
      await _apiClient.put(
        ApiEndpoints.updateLocation,
        data: {
          'latitude': current.latitude,
          'longitude': current.longitude,
          'accuracy': current.accuracy,
        },
      );
      _lastSentPosition = current;
    } catch (_) {
      // Bỏ qua lỗi tạm thời, lần sau sẽ gửi vị trí mới nhất
    }

    final nextInterval = isMoving
        ? AppConstants.movingLocationIntervalSeconds
        : AppConstants.stationaryLocationIntervalSeconds;
    _scheduleNext(nextInterval);
  }
}