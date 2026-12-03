import 'package:flutter/foundation.dart';
import '../../../core/error/app_exception.dart';
import '../model/flash_deal_model.dart';
import '../model/shop_model.dart';
import '../repository/shop_repository.dart';

class ShopDetailViewModel extends ChangeNotifier {
  final ShopRepository _repository;

  ShopDetailViewModel(this._repository);

  bool _isLoading = false;
  String? _errorMessage;
  ShopModel? _shop;
  List<FlashDealModel> _activeDeals = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  ShopModel? get shop => _shop;
  List<FlashDealModel> get activeDeals => _activeDeals;

  Future<void> loadShop(String shopId, {ShopModel? initial}) async {
    if (initial != null) {
      _shop = initial;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _shop = await _repository.getShopDetail(shopId);
      _activeDeals = await _repository.getShopDeals(shopId, status: 'ACTIVE');
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      // Giữ initial nếu có
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> cancelDeal(String shopId, String dealId) async {
    try {
      await _repository.cancelFlashDeal(shopId: shopId, dealId: dealId);
      _activeDeals.removeWhere((d) => d.id == dealId);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }
}