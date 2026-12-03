import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../model/event_model.dart';
import '../model/participant_model.dart';

class EventApiService {
  final ApiClient _apiClient;

  EventApiService(this._apiClient);

  Future<EventModel> createEvent({
    required String title,
    required String type,
    required String description,
    required double latitude,
    required double longitude,
    required String placeName,
    required DateTime startTime,
    required DateTime endTime,
    required bool isLive,
    int? maxParticipants,
    String audience = 'EVERYONE',
  }) async {
    // OpenAPI: bỏ qua start_time nếu là Live Pin bắt đầu ngay lập tức
    final payload = <String, dynamic>{
      'title': title,
      'type': type,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'place_name': placeName,
      if (!isLive) 'start_time': startTime.toUtc().toIso8601String(),
      'end_time': endTime.toUtc().toIso8601String(),
      if (maxParticipants != null) 'max_participants': maxParticipants,
      'audience': audience,
    };

    final response = await _apiClient.dio.post(
      ApiEndpoints.events,
      data: payload,
    );
    final data = response.data?['data'] as Map<String, dynamic>? ?? response.data!;
    return EventModel.fromJson(data);
  }

  Future<List<EventModel>> getNearbyEvents({
    required double latitude,
    required double longitude,
    int radiusMeters = 5000,
  }) async {
    final response = await _apiClient.dio.get(
      ApiEndpoints.events,
      queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
        'radius': radiusMeters,
      },
    );
    final list = (response.data?['items'] ?? response.data?['data'] ?? []) as List<dynamic>;
    return list
        .map((e) => EventModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future <Map<String, dynamic>> getEventDetail(String eventId) async {
    final response = await _apiClient.dio.get(
      ApiEndpoints.eventDetail(eventId),
    );
    return response.data?['data'] as Map<String, dynamic>? ?? response.data!;
  }

  Future<void> requestToJoin(String eventId) async {
    await _apiClient.dio.post(ApiEndpoints.eventRequests(eventId));
  }

  Future<List<ParticipantModel>> getEventParticipants(
    String eventId, {
    String? status, // 'PENDING' | 'APPROVED'
  }) async {
    final response = await _apiClient.dio.get(
      ApiEndpoints.eventParticipants(eventId),
      queryParameters: {
        if (status != null) 'status': status,
      },
    );
    final list = (response.data?['items'] ?? response.data?['data'] ?? []) as List<dynamic>;
    return list
        .map((e) => ParticipantModel.fromJson(e as Map<String, dynamic>, eventId: eventId))
        .toList();
  }

  Future<void> respondToRequest({
    required String eventId,
    required String requestId,
    required String status, // 'APPROVED' | 'REJECTED'
  }) async {
    await _apiClient.dio.patch(
      ApiEndpoints.eventRequestAction(eventId, requestId),
      data: {'status': status},
    );
  }

  Future <void> cancelEvent(String eventId, {String? reason}) async {
    await _apiClient.dio.post(
      ApiEndpoints.cancelEvent(eventId),
      data: {
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      },
    );
  }
}