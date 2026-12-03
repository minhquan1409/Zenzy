import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/error/app_exception.dart';
import '../../../services/connectivity_service.dart';
import '../../../services/location_service.dart';
import '../../../services/socket_service.dart';
import '../../events/model/event_model.dart';
import '../../shops/model/shop_model.dart';
import '../model/friend_location.dart';
import '../model/map_data.dart';
import '../repository/map_repository.dart';


enum MapFilterType { all, friends, events, shops }

class MapViewModel extends ChangeNotifier {
  final MapRepository _mapRepository;
  final LocationService _locationService;
  final SocketService _socketService;
  final ConnectivityService _connectivityService;
  final  Geocoding geocoding = Geocoding();
  


  MapViewModel({
    required MapRepository mapRepository,
    required LocationService locationService,
    required SocketService socketService,
    required ConnectivityService connectivityService,
  })  : _mapRepository = mapRepository,
        _locationService = locationService,
        _socketService = socketService,
        _connectivityService = connectivityService {
    _listenSocketEvents();
  }

  // Mặc định Quận 1, TP.HCM khi chưa có tín hiệu GPS
  LatLng _currentCenter = const LatLng(10.7725, 106.6980);
  String _currentAreaName = 'Đang xác định vị trí...';
  int _cameraMoveVersion = 0;

  bool _isLocating = true;
  bool _isLoading = false;
  bool _isOffline = false;
  String? _errorMessage;
  DateTime? _lastUpdatedAt;

  MapFilterType _selectedFilter = MapFilterType.all;
  List<FriendLocation> _friends = [];
  List<EventModel> _events = [];
  List<ShopModel> _shops = [];

  StreamSubscription? _locUpdateSub;
  StreamSubscription? _locHideSub;
  StreamSubscription? _eventSub;
  StreamSubscription<Position>? _gpsStreamSub;

  LatLng get currentCenter => _currentCenter;
  String get currentAreaName => _currentAreaName;
  int get cameraMoveVersion => _cameraMoveVersion;
  bool get isLocating => _isLocating;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  String? get errorMessage => _errorMessage;
  DateTime? get lastUpdatedAt => _lastUpdatedAt;
  MapFilterType get selectedFilter => _selectedFilter;

  List<FriendLocation> get friends =>
      (_selectedFilter == MapFilterType.all || _selectedFilter == MapFilterType.friends)
          ? _friends
          : const [];

  List<EventModel> get events =>
      (_selectedFilter == MapFilterType.all || _selectedFilter == MapFilterType.events)
          ? _events
          : const [];

  List<ShopModel> get shops =>
      (_selectedFilter == MapFilterType.all || _selectedFilter == MapFilterType.shops)
          ? _shops
          : const [];

  EventModel? get featuredLiveEvent {
    try {
      return _events.firstWhere((e) => e.isLive && e.status == 'OPEN');
    } catch (_) {
      return _events.isNotEmpty ? _events.first : null;
    }
  }

  void setFilter(MapFilterType filter) {
    if (_selectedFilter == filter) {
      _selectedFilter = MapFilterType.all;
    } else {
      _selectedFilter = filter;
    }
    notifyListeners();
  }

  Future<void> initializeMap() async {
    await recenterToMyLocation();
    _startLiveGpsTracking();
  }

  void _startLiveGpsTracking() {
    _gpsStreamSub?.cancel();
    _gpsStreamSub = _locationService
        .getPositionStream(distanceFilterMeters: 15)
        .listen((pos) {
      final newCoords = LatLng(pos.latitude, pos.longitude);
      _currentCenter = newCoords;
      _cameraMoveVersion++;
      _lastUpdatedAt = DateTime.now();
      notifyListeners();

      unawaited(_resolveAreaName(newCoords));

      if (_connectivityService.isOnline) {
        _mapRepository
            .pushMyLocation(
              latitude: newCoords.latitude,
              longitude: newCoords.longitude,
              accuracy: pos.accuracy,
            )
            .catchError((_) {});
      }
    });
  }

  Future<void> recenterToMyLocation() async {
    _isLocating = true;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final pos = await _locationService.getCurrentPosition();
    if (pos != null) {
      _currentCenter = LatLng(pos.latitude, pos.longitude);
    }

    _cameraMoveVersion++;
    _isLocating = false;
    notifyListeners();

    // Dịch ngược tọa độ sang tên quận/thành phố thực tế (chạy song song)
    unawaited(_resolveAreaName(_currentCenter));

    await refreshNearby();
  }

  Future<void> _resolveAreaName(LatLng coords) async {
    try {
      final placemarks = await geocoding.placemarkFromCoordinates(coords.latitude, coords.longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final parts = <String>[
          if (place.subLocality != null && place.subLocality!.isNotEmpty)
            place.subLocality!
          else if (place.locality != null && place.locality!.isNotEmpty)
            place.locality!,
          if (place.subAdministrativeArea != null &&
              place.subAdministrativeArea!.isNotEmpty)
            place.subAdministrativeArea!
          else if (place.administrativeArea != null &&
              place.administrativeArea!.isNotEmpty)
            place.administrativeArea!,
        ];

        if (parts.isNotEmpty) {
          _currentAreaName = parts.take(2).join(', ');
          notifyListeners();
          return;
        }
      }
    } catch (_) {
      // Fallback sang tọa độ rút gọn nếu máy không có dịch vụ Geocoding
    }
    _currentAreaName =
        '${coords.latitude.toStringAsFixed(4)}, ${coords.longitude.toStringAsFixed(4)}';
    notifyListeners();
  }

  Future<void> updateCenter(LatLng newCenter) async {
    _currentCenter = newCenter;
    _cameraMoveVersion++;
    notifyListeners();
  }

  

  Future<void> refreshNearby({LatLng? center, bool updateAreaLabel = false}) async {
    if (center != null) {
      _currentCenter = center;
      if (updateAreaLabel) {
        unawaited(_resolveAreaName(center));
      }
    }

    if (!_connectivityService.isOnline) {
      _isOffline = true;
      _loadFromCache();
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isOffline = false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _mapRepository.fetchNearby(
        latitude: _currentCenter.latitude,
        longitude: _currentCenter.longitude,
      );
      _applyMapData(data);
      _lastUpdatedAt = DateTime.now();

      _mapRepository
          .pushMyLocation(
            latitude: _currentCenter.latitude,
            longitude: _currentCenter.longitude,
          )
          .catchError((_) {});
    } on AppException catch (e) {
      if (e.code == 'NETWORK_ERROR') {
        _isOffline = true;
        _loadFromCache();
      } else {
        _errorMessage = e.message;
      }
    } catch (_) {
      _isOffline = true;
      _loadFromCache();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _loadFromCache() {
    final cached = _mapRepository.getCachedNearby();
    if (cached != null) {
      _applyMapData(cached);
    }
  }

  void _applyMapData(MapNearbyData data) {
    _friends = data.friends;
    _events = data.events;
    _shops = data.shops;
  }

  void _listenSocketEvents() {
    _locUpdateSub = _socketService.onLocationUpdate.listen((payload) {
      final userId = payload['user_id'] as String?;
      final lat = (payload['latitude'] as num?)?.toDouble();
      final lng = (payload['longitude'] as num?)?.toDouble();
      if (userId == null || lat == null || lng == null) return;

      final idx = _friends.indexWhere((f) => f.user.id == userId);
      if (idx != -1) {
        final old = _friends[idx];
        _friends[idx] = FriendLocation(
          user: old.user,
          latitude: lat,
          longitude: lng,
          accuracy: (payload['accuracy'] as num?)?.toDouble(),
          updatedAt: DateTime.now().toUtc(),
        );
        notifyListeners();
      }
    });

    _locHideSub = _socketService.onLocationHide.listen((payload) {
      final userId = payload['user_id'] as String?;
      if (userId == null) return;
      _friends.removeWhere((f) => f.user.id == userId);
      notifyListeners();
    });

    _eventSub = _socketService.onEventUpdated.listen((payload) {
      final status = payload['status'] as String?;
      final id = payload['id'] as String?;
      if (id != null &&
          (status == 'HIDDEN' || status == 'REMOVED' || status == 'CANCELLED')) {
        _events.removeWhere((e) => e.id == id);
        notifyListeners();
      } else if (payload['title'] != null) {
        final updated = EventModel.fromJson(payload);
        final idx = _events.indexWhere((e) => e.id == updated.id);
        if (idx != -1) {
          _events[idx] = updated;
        } else {
          _events.insert(0, updated);
        }
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _locUpdateSub?.cancel();
    _locHideSub?.cancel();
    _eventSub?.cancel();
    _gpsStreamSub?.cancel();
    super.dispose();
  }
}