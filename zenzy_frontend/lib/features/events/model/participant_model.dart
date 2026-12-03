class ParticipantModel {
  final String id; // request_id từ server
  final String eventId;
  final String userId;
  final String displayName;
  final String username;
  final String? avatarUrl;
  final String role; // 'HOST' | 'MEMBER'
  final String status; // 'PENDING' | 'APPROVED' | 'REJECTED' | 'CANCELLED' | 'LEFT' | 'KICKED'
  final DateTime createdAt;

  const ParticipantModel({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.displayName,
    required this.username,
    this.avatarUrl,
    required this.role,
    required this.status,
    required this.createdAt,
  });

  factory ParticipantModel.fromJson(Map<String, dynamic> json, {String eventId = ''}) {
    final user = json['user'] as Map<String, dynamic>? ?? {};
    final rawDate = (json['requested_at'] ?? json['created_at']) as String?;
    return ParticipantModel(
      id: (json['request_id'] ?? json['id'] ?? json['_id'] ?? '') as String,
      eventId: (json['event_id'] ?? eventId) as String,
      userId: (json['user_id'] ?? user['id'] ?? '') as String,
      displayName: (user['display_name'] ?? json['display_name'] ?? 'User') as String,
      username: (user['username'] ?? json['username'] ?? 'member') as String,
      avatarUrl: (user['avatar_url'] ?? json['avatar_url']) as String?,
      role: (json['role'] ?? 'MEMBER') as String,
      status: (json['status'] ?? 'PENDING') as String,
      createdAt: rawDate != null
          ? DateTime.tryParse(rawDate) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}