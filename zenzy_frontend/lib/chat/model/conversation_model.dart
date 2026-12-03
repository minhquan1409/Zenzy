import '../../features/friends/model/friend_model.dart';
import 'message_model.dart';

class ConversationModel {
  final String id;
  final String type; // 'DIRECT' | 'GROUP' | 'EVENT'
  final String? name;
  final FriendModel? otherUser;
  final String? eventId;
  final int memberCount;
  final MessageModel? lastMessage;
  final int unreadCount;
  final bool muted;
  final DateTime updatedAt;

  const ConversationModel({
    required this.id,
    required this.type,
    this.name,
    this.otherUser,
    this.eventId,
    this.memberCount = 2,
    this.lastMessage,
    this.unreadCount = 0,
    this.muted = false,
    required this.updatedAt,
  });

  static int _toInt(dynamic v, [int fallback = 0]) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? fallback;
    return fallback;
  }

  String get displayTitle {
    if (type == 'DIRECT' && otherUser != null) {
      return otherUser!.displayName;
    }
    if (name != null && name!.trim().isNotEmpty) {
      return name!;
    }
    return type == 'EVENT' ? 'Event Chat' : 'Group Chat';
  }

  String? get displayAvatar =>
      type == 'DIRECT' ? otherUser?.avatarUrl : null;

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      type: (json['type'] ?? 'DIRECT').toString(),
      name: json['name']?.toString(),
      otherUser: json['other_user'] is Map<String, dynamic>
          ? FriendModel.fromJson(json['other_user'] as Map<String, dynamic>)
          : null,
      eventId: json['event_id']?.toString(),
      memberCount: _toInt(json['member_count'], 2),
      lastMessage: json['last_message'] is Map<String, dynamic>
          ? MessageModel.fromJson(json['last_message'] as Map<String, dynamic>)
          : null,
      unreadCount: _toInt(json['unread_count'], 0),
      muted: json['muted'] == true,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())?.toLocal() ??
              DateTime.now()
          : DateTime.now(),
    );
  }

  ConversationModel copyWith({
    String? name,
    MessageModel? lastMessage,
    int? unreadCount,
    bool? muted,
    DateTime? updatedAt,
  }) {
    return ConversationModel(
      id: id,
      type: type,
      name: name ?? this.name,
      otherUser: otherUser,
      eventId: eventId,
      memberCount: memberCount,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
      muted: muted ?? this.muted,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}