import 'dart:convert';

class PendingAction {
  final String id; // Idempotency-Key (UUID)
  final String method; // 'POST' | 'PUT' | 'PATCH'
  final String endpoint;
  final Map<String, dynamic> payload;
  final DateTime createdAt;

  PendingAction({
    required this.id,
    required this.method,
    required this.endpoint,
    required this.payload,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().toUtc();

  Map<String, dynamic> toJson() => {
        'id': id,
        'method': method,
        'endpoint': endpoint,
        'payload': payload,
        'created_at': createdAt.toIso8601String(),
      };

  factory PendingAction.fromJson(Map<String, dynamic> json) => PendingAction(
        id: json['id'] as String,
        method: json['method'] as String,
        endpoint: json['endpoint'] as String,
        payload: Map<String, dynamic>.from(json['payload'] as Map),
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  String toRawJson() => jsonEncode(toJson());
  factory PendingAction.fromRawJson(String raw) =>
      PendingAction.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}