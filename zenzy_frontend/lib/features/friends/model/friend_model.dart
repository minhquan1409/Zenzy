class FriendModel {
  final String id;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final String? bio;
  final bool isOnline;
  final String friendshipStatus; // 'FRIENDS' | 'REQUEST_SENT' | 'NONE'

  const FriendModel({
    required this.id,
    required this.username,
    required this.displayName,
    this.avatarUrl,
    this.bio,
    this.isOnline = false,
    this.friendshipStatus = 'FRIENDS',
  });

  factory FriendModel.fromJson(Map<String, dynamic> json) {
    final userObj = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : json;
    return FriendModel(
      id: (userObj['id'] ?? userObj['_id'] ?? '').toString(),
      username: (userObj['username'] ?? '').toString(),
      displayName:
          (userObj['display_name'] ?? userObj['username'] ?? 'User').toString(),
      avatarUrl: userObj['avatar_url']?.toString(),
      bio: userObj['bio']?.toString(),
      isOnline: userObj['is_online'] == true,
      // Ưu tiên đọc key từ nhiều nơi, mặc định đổi thành NONE
      friendshipStatus: (userObj['friendship_status'] ??
              json['friendship_status'] ??
              json['status'] ??
              'NONE')
          .toString(),
    );
  }

  FriendModel copyWith({
    String? id,
    String? username,
    String? displayName,
    String? avatarUrl,
    String? bio,
    bool? isOnline,
    String? friendshipStatus,
  }) {
    return FriendModel(
      id: id ?? this.id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      isOnline: isOnline ?? this.isOnline,
      friendshipStatus: friendshipStatus ?? this.friendshipStatus,
    );
  }
}