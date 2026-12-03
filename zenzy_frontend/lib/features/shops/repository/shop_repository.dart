// TODO: shop_repository.dart
import '../model/flash_deal_model.dart';
import '../model/menu_item_model.dart';
import '../model/shop_model.dart';
import '../service/shop_api_service.dart';

class ShopRepository {
  final ShopApiService _apiService;

  ShopRepository(this._apiService);

  Future<ShopModel> registerShop({
    required String name,
    required String address,
    required double latitude,
    required double longitude,
    String? description,
    String? hours,
    String? coverUrl,
    List<MenuItemModel> menu = const [],
  }) {
    return _apiService.registerShop(
      name: name,
      address: address,
      latitude: latitude,
      longitude: longitude,
      description: description,
      hours: hours,
      coverUrl: coverUrl,
      menu: menu,
    );
  }

  Future<List<ShopModel>> getMyShops() => _apiService.getMyShops();

  Future<ShopModel> getShopDetail(String shopId) =>
      _apiService.getShopDetail(shopId);

  Future<List<FlashDealModel>> getShopDeals(
    String shopId, {
    String status = 'ACTIVE',
  }) =>
      _apiService.getShopDeals(shopId, status: status);

  Future<FlashDealModel> createFlashDeal({
    required String shopId,
    required String title,
    required String discount,
    DateTime? startTime,
    required DateTime endTime,
  }) =>
      _apiService.createFlashDeal(
        shopId: shopId,
        title: title,
        discount: discount,
        startTime: startTime,
        endTime: endTime,
      );

  Future<void> cancelFlashDeal({
    required String shopId,
    required String dealId,
  }) =>
      _apiService.cancelFlashDeal(shopId: shopId, dealId: dealId);
}