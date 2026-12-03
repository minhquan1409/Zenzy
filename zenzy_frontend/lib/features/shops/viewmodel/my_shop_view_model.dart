// TODO: my_shop_view_model.dart
import 'package:flutter/foundation.dart';
import '../model/shop_model.dart';
import '../repository/shop_repository.dart';

class MyShopViewModel extends ChangeNotifier {
  final ShopRepository _repository;

  MyShopViewModel(this._repository);

  bool _isLoading = false;
  List<ShopModel> _shops = [];

  bool get isLoading => _isLoading;
  List<ShopModel> get shops => _shops;

  Future<void> loadMyShops() async {
    _isLoading = true;
    notifyListeners();
    try {
      _shops = await _repository.getMyShops();
    } catch (_) {
      _shops = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}