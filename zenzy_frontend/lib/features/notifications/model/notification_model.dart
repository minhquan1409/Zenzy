import 'package:flutter/foundation.dart';

class NotificationModel {
  final String id;
  final String type;
  final String title;
  final String body;
  final bool isRead;
  final Map<String, dynamic> data;
  final String? actorId;
  final String? actorAvatarUrl;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.isRead,
    this.data = const {},
    this.actorId,
    this.actorAvatarUrl,
    required this.createdAt,
  });

  static String? _nonEmpty(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  static String _humanizeType(String type) {
    final clean = type.replaceAll('_', ' ').trim().toLowerCase();
    if (clean.isEmpty) return 'Notification';
    return clean[0].toUpperCase() + clean.substring(1);
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'] ?? json['payload'];
    final dataMap =
        rawData is Map ? Map<String, dynamic>.from(rawData) : <String, dynamic>{};

    final rawActor =
        json['actor'] ?? json['from_user'] ?? json['sender'] ?? dataMap['actor'];
    final actorMap =
        rawActor is Map ? Map<String, dynamic>.from(rawActor) : <String, dynamic>{};

    final actorId = _nonEmpty(actorMap['id'] ?? json['actor_id'] ?? dataMap['user_id']);
    final actorName = _nonEmpty(
      actorMap['display_name'] ??
          actorMap['username'] ??
          json['actor_name'] ??
          dataMap['actor_name'] ??
          dataMap['username'],
    );
    final actorAvatar = _nonEmpty(actorMap['avatar_url'] ?? json['avatar_url']);

    final type = (_nonEmpty(json['type']) ?? 'SYSTEM').toUpperCase();
    final eventTitle = _nonEmpty(
      dataMap['event_title'] ?? dataMap['title'] ?? json['event_title'],
    );
    final shopName = _nonEmpty(dataMap['shop_name'] ?? json['shop_name']);
    final dealTitle = _nonEmpty(dataMap['deal_title'] ?? json['deal_title']);

    // Ưu tiên title/body nếu server có trả về, nếu null thì tự format theo type
    String? title = _nonEmpty(json['title'] ?? dataMap['notification_title']);
    String? body = _nonEmpty(
      json['body'] ??
          json['message'] ??
          json['content'] ??
          dataMap['body'] ??
          dataMap['message'] ??
          dataMap['content'],
    );

    if (title == null || body == null) {
      final formatted = _formatByType(
        type: type,
        actorName: actorName,
        eventTitle: eventTitle,
        shopName: shopName,
        dealTitle: dealTitle,
      );
      title ??= formatted.$1;
      body ??= formatted.$2;
    }

    if (kDebugMode && title == _humanizeType(type) && body.isEmpty) {
      debugPrint('UNMAPPED NOTIFICATION JSON: $json');
    }

    return NotificationModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      type: type,
      title: title,
      body: body,
      isRead: json['is_read'] == true ||
          json['read'] == true ||
          json['read_at'] != null,
      data: dataMap,
      actorId: actorId,
      actorAvatarUrl: actorAvatar,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())?.toLocal() ??
              DateTime.now()
          : DateTime.now(),
    );
  }

  static (String, String) _formatByType({
    required String type,
    String? actorName,
    String? eventTitle,
    String? shopName,
    String? dealTitle,
  }) {
    final who = actorName ?? 'Someone';
    final event = eventTitle != null ? '"$eventTitle"' : 'an event';

    if (type == 'FRIEND_REQUEST' || type == 'FRIEND_REQUEST_RECEIVED') {
      return ('New friend request', '$who sent you a friend request');
    }
    if (type == 'FRIEND_ACCEPTED' || type == 'FRIEND_REQUEST_ACCEPTED') {
      return ('Friend request accepted', '$who accepted your friend request');
    }
    if (type.contains('JOIN_REQUEST')) {
      return ('Event join request', '$who wants to join $event');
    }
    if (type.contains('APPROVED')) {
      return ('Join request approved', 'You are in! Approved for $event');
    }
    if (type.contains('REJECTED') || type.contains('DECLINED')) {
      return ('Join request declined', 'Your request for $event was declined');
    }
    if (type.contains('INVITE')) {
      return ('Event invitation', '$who invited you to $event');
    }
    if (type.contains('EVENT_CANCEL') || type.contains('EVENT_REMOVE')) {
      return ('Event cancelled', '${eventTitle ?? 'An event you joined'} was cancelled');
    }
    if (type.contains('EVENT_UPDATE')) {
      return ('Event updated', '${eventTitle ?? 'An event you joined'} has new details');
    }
    if (type.contains('EVENT') || type.contains('LIVE_PIN')) {
      return (
        eventTitle ?? 'Nearby event',
        actorName != null ? '$actorName is hosting $event' : 'Happening near you right now',
      );
    }
    if (type.contains('LIKE')) {
      return ('New like', '$who liked your post');
    }
    if (type.contains('COMMENT')) {
      return ('New comment', '$who commented on your post');
    }
    if (type.contains('DEAL') || type.contains('SHOP')) {
      return (
        shopName != null ? 'Flash deal at $shopName' : 'New flash deal nearby',
        dealTitle ?? 'Tap to view limited-time offer',
      );
    }
    if (type.contains('CHAT') || type.contains('MESSAGE')) {
      return (who, 'Sent you a message');
    }

    return (_humanizeType(type), actorName ?? eventTitle ?? '');
  }

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      type: type,
      title: title,
      body: body,
      isRead: isRead ?? this.isRead,
      data: data,
      actorId: actorId,
      actorAvatarUrl: actorAvatarUrl,
      createdAt: createdAt,
    );
  }
}