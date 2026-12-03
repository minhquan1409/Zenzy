import '../../../services/local_database_service.dart';
import '../model/map_data.dart';
import '../service/map_api_service.dart';

class MapRepository {
  static const String _cacheKey = 'cached_map_nearby';
  final MapApiService _apiService;
  final LocalDatabaseService _localDb;

  MapRepository(this._apiService, this._localDb);

  Future<MapNearbyData> fetchNearby({
    required double latitude,
    required double longitude,
    double radius = 5000,
    String? types,
  }) async {
    final data = await _apiService.getNearby(
      latitude: latitude,
      longitude: longitude,
      radius: radius,
      types: types,
    );
    await _localDb.saveCache(_cacheKey, data.toJson());
    return data;
  }

  MapNearbyData? getCachedNearby() {
    final raw = _localDb.getCache(_cacheKey);
    if (raw == null) return null;
    return MapNearbyData.fromJson(raw);
  }

  Future<List<Map<String, dynamic>>> search({
    required String query,
    String? type,
    double? latitude,
    double? longitude,
  }) {
    return _apiService.searchNearby(
      query: query,
      type: type,
      latitude: latitude,
      longitude: longitude,
    );
  }

  Future<void> pushMyLocation({
    required double latitude,
    required double longitude,
    double? accuracy,
  }) {
    return _apiService.updateMyLocation(
      latitude: latitude,
      longitude: longitude,
      accuracy: accuracy,
    );
  }
}