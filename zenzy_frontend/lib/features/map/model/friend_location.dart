import '../../auth/model/user_model.dart';

class FriendLocation {
  final PublicUser user;
  final double latitude;
  final double longitude;
  final double? accuracy;
  final DateTime updatedAt;

  const FriendLocation({
    required this.user,
    required this.latitude,
    required this.longitude,
    this.accuracy,
    required this.updatedAt,
  });

  factory FriendLocation.fromJson(Map<String, dynamic> json) {
    return FriendLocation(
      user: PublicUser.fromJson(json['user'] as Map<String, dynamic>),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      accuracy: (json['accuracy'] as num?)?.toDouble(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() => {
        'user': user.toJson(),
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': accuracy,
        'updated_at': updatedAt.toIso8601String(),
      };
}