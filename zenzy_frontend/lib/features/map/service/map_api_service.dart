import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../model/map_data.dart';

class MapApiService {
  final ApiClient _apiClient;

  MapApiService(this._apiClient);

  Future<MapNearbyData> getNearby({
    required double latitude,
    required double longitude,
    double radius = 5000,
    String? types,
  }) async {
    final query = <String, dynamic>{
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius,
    };
    if (types != null && types.isNotEmpty) {
      query['types'] = types;
    }

    final res = await _apiClient.get(
      ApiEndpoints.mapNearby,
      queryParameters: query,
    );
    return MapNearbyData.fromJson(res.data ?? const {});
  }

  Future<List<Map<String, dynamic>>> searchNearby({
    required String query,
    String? type, // SHOP | EVENT
    double? latitude,
    double? longitude,
  }) async {
    final params = <String, dynamic>{'q': query};
    if (type != null) params['type'] = type;
    if (latitude != null) params['latitude'] = latitude;
    if (longitude != null) params['longitude'] = longitude;

    final res = await _apiClient.get(
      ApiEndpoints.search,
      queryParameters: params,
    );
    final items = res.data?['items'] as List<dynamic>? ?? [];
    return items.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> updateMyLocation({
    required double latitude,
    required double longitude,
    double? accuracy,
  }) async {
    await _apiClient.put<void>(
      ApiEndpoints.updateLocation,
      data: {
        'latitude': latitude,
        'longitude': longitude,
        if (accuracy != null) 'accuracy': accuracy,
      },
    );
  }
}