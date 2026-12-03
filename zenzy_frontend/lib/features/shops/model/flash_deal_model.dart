class FlashDealModel {
  final String id;
  final String shopId;
  final String title;
  final String discount;
  final DateTime startTime;
  final DateTime endTime;
  final String status; // 'ACTIVE' | 'ENDED' | 'CANCELLED'
  final int remainingSeconds;

  const FlashDealModel({
    required this.id,
    required this.shopId,
    required this.title,
    required this.discount,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.remainingSeconds,
  });

  factory FlashDealModel.fromJson(Map<String, dynamic> json) {
    return FlashDealModel(
      id: json['id'] as String,
      shopId: json['shop_id'] as String,
      title: json['title'] as String,
      discount: json['discount'] as String,
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: DateTime.parse(json['end_time'] as String),
      status: json['status'] as String,
      remainingSeconds: json['remaining_seconds'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shop_id': shopId,
      'title': title,
      'discount': discount,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'status': status,
      'remaining_seconds': remainingSeconds,
    };
  }
}