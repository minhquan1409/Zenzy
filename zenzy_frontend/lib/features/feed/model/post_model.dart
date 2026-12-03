import 'comment_model.dart';

class PostModel {
  final String id;
  final CommentAuthor author;
  final String text;
  final List<String> photoUrls;
  final String? placeName;
  final double? latitude;
  final double? longitude;
  final int likeCount;
  final int commentCount;
  final bool likedByMe;
  final bool savedByMe;
  final bool isMine;
  final DateTime createdAt;

  const PostModel({
    required this.id,
    required this.author,
    this.text = '',
    this.photoUrls = const [],
    this.placeName,
    this.latitude,
    this.longitude,
    this.likeCount = 0,
    this.commentCount = 0,
    this.likedByMe = false,
    this.savedByMe = false,
    this.isMine = false,
    required this.createdAt,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    final rawPhotos = json['photo_urls'] as List<dynamic>? ?? [];
    return PostModel(
      id: (json['id'] ?? json['_id'] ?? '') as String,
      author: CommentAuthor.fromJson(
        (json['author'] as Map<String, dynamic>?) ?? const {},
      ),
      text: (json['text'] ?? '') as String,
      photoUrls: rawPhotos.map((e) => e.toString()).toList(),
      placeName: json['place_name'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      likeCount: (json['like_count'] as num?)?.toInt() ?? 0,
      commentCount: (json['comment_count'] as num?)?.toInt() ?? 0,
      likedByMe: (json['liked_by_me'] ?? false) as bool,
      savedByMe: (json['saved_by_me'] ?? false) as bool,
      isMine: (json['is_mine'] ?? false) as bool,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String).toLocal()
          : DateTime.now(),
    );
  }

  PostModel copyWith({
    String? text,
    int? likeCount,
    int? commentCount,
    bool? likedByMe,
    bool? savedByMe,
  }) {
    return PostModel(
      id: id,
      author: author,
      text: text ?? this.text,
      photoUrls: photoUrls,
      placeName: placeName,
      latitude: latitude,
      longitude: longitude,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      likedByMe: likedByMe ?? this.likedByMe,
      savedByMe: savedByMe ?? this.savedByMe,
      isMine: isMine,
      createdAt: createdAt,
    );
  }
}