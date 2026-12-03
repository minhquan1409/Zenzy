import '../model/event_model.dart';
import '../model/participant_model.dart';
import '../service/event_api_service.dart';

class EventRepository {
  final EventApiService _apiService;

  EventRepository(this._apiService);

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
  }) {
    return _apiService.createEvent(
      title: title,
      type: type,
      description: description,
      latitude: latitude,
      longitude: longitude,
      placeName: placeName,
      startTime: startTime,
      endTime: endTime,
      isLive: isLive,
      maxParticipants: maxParticipants,
      audience: audience,
    );
  }

  Future<List<EventModel>> getNearbyEvents({
    required double latitude,
    required double longitude,
    int radiusMeters = 5000,
  }) {
    return _apiService.getNearbyEvents(
      latitude: latitude,
      longitude: longitude,
      radiusMeters: radiusMeters,
    );
  }

  Future<Map<String, dynamic>> getEventDetail(String eventId) =>
      _apiService.getEventDetail(eventId);

  Future<void> requestToJoin(String eventId) =>
      _apiService.requestToJoin(eventId);

  Future<List<ParticipantModel>> getEventParticipants(
    String eventId, {
    String? status,
  }) =>
      _apiService.getEventParticipants(eventId, status: status);

  Future<void> cancelEvent(String eventId, {String? reason}) =>
      _apiService.cancelEvent(eventId, reason: reason);

  Future<void> respondToRequest({
    required String eventId,
    required String requestId,
    required String status,
  }) =>
      _apiService.respondToRequest(
        eventId: eventId,
        requestId: requestId,
        status: status,
      );

}