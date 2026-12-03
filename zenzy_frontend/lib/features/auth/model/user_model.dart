class PublicUser {
  final String id;
  final String username;
  final String displayName;
  final String? avatarUrl;

  const PublicUser({
    required this.id,
    required this.username,
    required this.displayName,
    this.avatarUrl,
  });

  factory PublicUser.fromJson(Map<String, dynamic> json) {
    return PublicUser(
      id: (json['id'] ?? json['_id'] ?? '') as String,
      username: (json['username'] ?? '') as String,
      displayName: (json['display_name'] ?? json['username'] ?? '') as String,
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'display_name': displayName,
        'avatar_url': avatarUrl,
      };
}

class PrivacySettings {
  final bool ghostMode;
  final bool sharingEnabled;
  final String audience; // FRIENDS | CLOSE_FRIENDS
  final DateTime? shareUntil;
  final bool precise;
  final List<String> hiddenFrom;
  final bool guardianConsentRequired;
  final bool discoverable;

  const PrivacySettings({
    this.ghostMode = false,
    this.sharingEnabled = true,
    this.audience = 'FRIENDS',
    this.shareUntil,
    this.precise = true,
    this.hiddenFrom = const [],
    this.guardianConsentRequired = false,
    this.discoverable = true,
  });

  factory PrivacySettings.fromJson(Map<String, dynamic> json) {
    return PrivacySettings(
      ghostMode: json['ghost_mode'] as bool? ?? false,
      sharingEnabled: json['sharing_enabled'] as bool? ?? true,
      audience: json['audience'] as String? ?? 'FRIENDS',
      shareUntil: json['share_until'] != null
          ? DateTime.tryParse(json['share_until'] as String)
          : null,
      precise: json['precise'] as bool? ?? true,
      hiddenFrom: (json['hidden_from'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      guardianConsentRequired:
          json['guardian_consent_required'] as bool? ?? false,
      discoverable: json['discoverable'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'ghost_mode': ghostMode,
        'sharing_enabled': sharingEnabled,
        'audience': audience,
        'share_until': shareUntil?.toUtc().toIso8601String(),
        'precise': precise,
        'hidden_from': hiddenFrom,
        'discoverable': discoverable,
      };
}

class SelfUser extends PublicUser {
  final String bio;
  final String role;
  final String status;
  final String dateOfBirth;
  final bool guardianConsent;
  final bool hasPassword;
  final String? email;
  final int friendsCount;
  final int eventsJoined;
  final int postsCount;
  final DateTime? createdAt;

  const SelfUser({
    required super.id,
    required super.username,
    required super.displayName,
    super.avatarUrl,
    this.bio = '',
    this.role = 'USER',
    this.status = 'ACTIVE',
    required this.dateOfBirth,
    this.guardianConsent = false,
    this.hasPassword = true,
    this.email,
    this.friendsCount = 0,
    this.eventsJoined = 0,
    this.postsCount = 0,
    this.createdAt,
  });

  factory SelfUser.fromJson(Map<String, dynamic> json) {
    return SelfUser(
      id: (json['id'] ?? json['_id'] ?? '') as String,
      username: (json['username'] ?? '') as String,
      displayName: (json['display_name'] ?? json['username'] ?? '') as String,
      avatarUrl: json['avatar_url'] as String?,
      bio: json['bio'] as String? ?? '',
      role: json['role'] as String? ?? 'USER',
      status: json['status'] as String? ?? 'ACTIVE',
      dateOfBirth: json['date_of_birth'] as String? ?? '2000-01-01',
      guardianConsent: json['guardian_consent'] as bool? ?? false,
      hasPassword: json['has_password'] as bool? ?? true,
      email: json['email'] as String?,
      friendsCount: (json['friends_count'] as num?)?.toInt() ?? 0,
      eventsJoined: (json['events_joined'] as num?)?.toInt() ?? 0,
      postsCount: (json['posts_count'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}

class UserProfile extends PublicUser {
  final String bio;
  final int friendsCount;
  final int eventsJoined;
  final int postsCount;
  final String friendshipStatus; // NONE | FRIENDS | PENDING_OUTGOING | PENDING_INCOMING | BLOCKED | SELF
  final String? friendRequestId;
  final bool closeFriend;

  const UserProfile({
    required super.id,
    required super.username,
    required super.displayName,
    super.avatarUrl,
    this.bio = '',
    this.friendsCount = 0,
    this.eventsJoined = 0,
    this.postsCount = 0,
    this.friendshipStatus = 'NONE',
    this.friendRequestId,
    this.closeFriend = false,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: (json['id'] ?? json['_id'] ?? '') as String,
      username: (json['username'] ?? '') as String,
      displayName: (json['display_name'] ?? json['username'] ?? '') as String,
      avatarUrl: json['avatar_url'] as String?,
      bio: json['bio'] as String? ?? '',
      friendsCount: (json['friends_count'] as num?)?.toInt() ?? 0,
      eventsJoined: (json['events_joined'] as num?)?.toInt() ?? 0,
      postsCount: (json['posts_count'] as num?)?.toInt() ?? 0,
      friendshipStatus: json['friendship_status'] as String? ?? 'NONE',
      friendRequestId: json['friend_request_id'] as String?,
      closeFriend: json['close_friend'] as bool? ?? false,
    );
  }
}