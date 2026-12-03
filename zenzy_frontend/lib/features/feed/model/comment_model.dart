class CommentAuthor {
  final String id;
  final String username;
  final String displayName;
  final String? avatarUrl;

  const CommentAuthor({
    required this.id,
    required this.username,
    required this.displayName,
    this.avatarUrl,
  });

  factory CommentAuthor.fromJson(Map<String, dynamic> json) {
    return CommentAuthor(
      id: (json['id'] ?? json['_id'] ?? '') as String,
      username: (json['username'] ?? '') as String,
      displayName: (json['display_name'] ?? json['username'] ?? '') as String,
      avatarUrl: json['avatar_url'] as String?,
    );
  }
}

class CommentModel {
  final String id;
  final CommentAuthor author;
  final String text;
  final DateTime createdAt;

  const CommentModel({
    required this.id,
    required this.author,
    required this.text,
    required this.createdAt,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: (json['id'] ?? json['_id'] ?? '') as String,
      author: CommentAuthor.fromJson(
        (json['author'] as Map<String, dynamic>?) ?? const {},
      ),
      text: (json['text'] ?? '') as String,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String).toLocal()
          : DateTime.now(),
    );
  }
}