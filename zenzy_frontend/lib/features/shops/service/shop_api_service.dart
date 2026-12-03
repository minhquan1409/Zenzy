import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../model/flash_deal_model.dart';
import '../model/menu_item_model.dart';
import '../model/shop_model.dart';

class ShopApiService {
  final ApiClient _apiClient;

  ShopApiService(this._apiClient);

  Future<ShopModel> registerShop({
    required String name,
    required String address,
    required double latitude,
    required double longitude,
    String? description,
    String? hours,
    String? coverUrl,
    List<MenuItemModel> menu = const [],
  }) async {
    final response = await _apiClient.dio.post(
      ApiEndpoints.shops,
      data: {
        'name': name,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        if (description != null && description.isNotEmpty)
          'description': description,
        if (hours != null && hours.isNotEmpty) 'hours': hours,
        if (coverUrl != null && coverUrl.isNotEmpty) 'cover_url': coverUrl,
        'menu': menu
            .map((m) => {
                  'name': m.name,
                  'price': m.price,
                  if (m.photoUrl != null) 'photo_url': m.photoUrl,
                })
            .toList(),
      },
    );
    final data =
        response.data?['data'] as Map<String, dynamic>? ?? response.data!;
    return ShopModel.fromJson(data);
  }

  Future<List<ShopModel>> getMyShops() async {
    final response = await _apiClient.dio.get(
      ApiEndpoints.myShops,
    );
    final list =
        (response.data?['items'] ?? response.data?['data'] ?? []) as List<dynamic>;
    return list
        .map((e) => ShopModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ShopModel> getShopDetail(String shopId) async {
    final response = await _apiClient.dio.get(
      ApiEndpoints.shopDetail(shopId),
    );
    final data =
        response.data?['data'] as Map<String, dynamic>? ?? response.data!;
    return ShopModel.fromJson(data);
  }

  Future<List<FlashDealModel>> getShopDeals(
    String shopId, {
    String status = 'ACTIVE',
  }) async {
    final response = await _apiClient.dio.get(
      ApiEndpoints.shopDeals(shopId),
      queryParameters: {'status': status},
    );
    final list =
        (response.data?['items'] ?? response.data?['data'] ?? []) as List<dynamic>;
    return list
        .map((e) => FlashDealModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<FlashDealModel> createFlashDeal({
    required String shopId,
    required String title,
    required String discount,
    DateTime? startTime,
    required DateTime endTime,
  }) async {
    final response = await _apiClient.dio.post(
      ApiEndpoints.shopDeals(shopId),
      data: {
        'title': title,
        'discount': discount,
        if (startTime != null) 'start_time': startTime.toUtc().toIso8601String(),
        'end_time': endTime.toUtc().toIso8601String(),
      },
    );
    final data =
        response.data?['data'] as Map<String, dynamic>? ?? response.data!;
    return FlashDealModel.fromJson(data);
  }

  Future<void> cancelFlashDeal({
    required String shopId,
    required String dealId,
  }) async {
    await _apiClient.dio.patch(
      ApiEndpoints.shopDealAction(shopId, dealId),
      data: {'status': 'CANCELLED'},
    );
  }
}