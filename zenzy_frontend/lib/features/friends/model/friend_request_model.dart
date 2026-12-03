import 'friend_model.dart';

class FriendRequestModel {
  final String id;
  final FriendModel fromUser;
  final DateTime createdAt;

  const FriendRequestModel({
    required this.id,
    required this.fromUser,
    required this.createdAt,
  });

  factory FriendRequestModel.fromJson(Map<String, dynamic> json) {
    // OpenAPI trả về object người dùng qua key 'user'
    final rawUser = (json['user'] ??
            json['from_user'] ??
            json['to_user'] ??
            json['sender'] ??
            const <String, dynamic>{})
        as Map<String, dynamic>;

    return FriendRequestModel(
      // OpenAPI trả về ID lời mời qua key 'request_id'
      id: (json['request_id'] ?? json['id'] ?? json['_id'] ?? '').toString(),
      fromUser: FriendModel.fromJson(rawUser),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())?.toLocal() ??
              DateTime.now()
          : DateTime.now(),
    );
  }
}