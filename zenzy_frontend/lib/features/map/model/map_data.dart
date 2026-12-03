import '../../events/model/event_model.dart';
import '../../shops/model/shop_model.dart';
import 'friend_location.dart';

class MapNearbyData {
  final List<FriendLocation> friends;
  final List<EventModel> events;
  final List<ShopModel> shops;
  final DateTime serverTime;

  const MapNearbyData({
    this.friends = const [],
    this.events = const [],
    this.shops = const [],
    required this.serverTime,
  });

  factory MapNearbyData.fromJson(Map<String, dynamic> json) {
    return MapNearbyData(
      friends: (json['friends'] as List<dynamic>? ?? [])
          .map((e) => FriendLocation.fromJson(e as Map<String, dynamic>))
          .toList(),
      events: (json['events'] as List<dynamic>? ?? [])
          .map((e) => EventModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      shops: (json['shops'] as List<dynamic>? ?? [])
          .map((e) => ShopModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      serverTime: json['server_time'] != null
          ? DateTime.parse(json['server_time'] as String)
          : DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() => {
        'friends': friends.map((e) => e.toJson()).toList(),
        'events': events.map((e) => e.toJson()).toList(),
        'shops': shops.map((e) => e.toJson()).toList(),
        'server_time': serverTime.toIso8601String(),
      };
}