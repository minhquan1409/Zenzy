import 'flash_deal_model.dart';
import 'menu_item_model.dart';

class ShopModel {
  final String id;
  final String? ownerId;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String hours;
  final String description;
  final String? coverUrl;
  final bool hasActiveDeal;
  final FlashDealModel? activeDeal;
  final List<MenuItemModel> menu;
  final String status; // 'PENDING' | 'APPROVED' | 'REJECTED'
  final bool isOwner;
  final String? rejectReason;

  const ShopModel({
    required this.id,
    this.ownerId,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.hours = '',
    this.description = '',
    this.coverUrl,
    this.hasActiveDeal = false,
    this.activeDeal,
    this.menu = const [],
    this.status = 'APPROVED',
    this.isOwner = false,
    this.rejectReason,
  });

  factory ShopModel.fromJson(Map<String, dynamic> json) {
    final rawMenu = json['menu'] as List<dynamic>? ?? [];
    return ShopModel(
      id: (json['id'] ?? json['_id'] ?? '') as String,
      ownerId: json['owner_id'] as String?,
      name: (json['name'] ?? '') as String,
      address: (json['address'] ?? '') as String,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      hours: (json['hours'] ?? '') as String,
      description: (json['description'] ?? '') as String,
      coverUrl: json['cover_url'] as String?,
      hasActiveDeal: (json['has_active_deal'] ?? false) as bool,
      activeDeal: json['active_deal'] != null
          ? FlashDealModel.fromJson(json['active_deal'] as Map<String, dynamic>)
          : null,
      menu: rawMenu
          .map((e) => MenuItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      status: (json['status'] ?? 'APPROVED') as String,
      isOwner: (json['is_owner'] ?? false) as bool,
      rejectReason: json['reject_reason'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'hours': hours,
      'description': description,
      'cover_url': coverUrl,
      'has_active_deal': hasActiveDeal,
      'active_deal': activeDeal?.toJson(),
      'menu': menu.map((e) => e.toJson()).toList(),
      'status': status,
      'is_owner': isOwner,
      if (rejectReason != null) 'reject_reason': rejectReason,
    };
  }
}