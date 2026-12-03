class EventModel {
  final String id;
  final String hostId;
  final String title;
  final String type; // 'EVENT' | 'SPORTS' | 'STUDY' | 'OTHER'
  final String description;
  final double latitude;
  final double longitude;
  final String placeName;
  final DateTime startTime;
  final DateTime endTime;
  final bool isLive;
  final int? maxParticipants;
  final int participantsCount;
  final int? spotsLeft;
  final String audience; // 'EVERYONE' | 'CLOSE_FRIENDS'
  final String status; // 'OPEN' | 'FULL' | 'CANCELLED' | 'ENDED' | 'HIDDEN' | 'REMOVED'

  const EventModel({
    required this.id,
    required this.hostId,
    required this.title,
    required this.type,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.placeName,
    required this.startTime,
    required this.endTime,
    required this.isLive,
    this.maxParticipants,
    required this.participantsCount,
    this.spotsLeft,
    required this.audience,
    required this.status,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] as String,
      hostId: json['host_id'] as String,
      title: json['title'] as String,
      type: json['type'] as String,
      description: json['description'] as String? ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      placeName: json['place_name'] as String? ?? '',
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: DateTime.parse(json['end_time'] as String),
      isLive: json['is_live'] as bool,
      maxParticipants: json['max_participants'] as int?,
      participantsCount: json['participants_count'] as int,
      spotsLeft: json['spots_left'] as int?,
      audience: json['audience'] as String,
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'host_id': hostId,
      'title': title,
      'type': type,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'place_name': placeName,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'is_live': isLive,
      'max_participants': maxParticipants,
      'participants_count': participantsCount,
      'spots_left': spotsLeft,
      'audience': audience,
      'status': status,
    };
  }
}