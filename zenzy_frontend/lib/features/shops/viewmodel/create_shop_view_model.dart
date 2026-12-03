import 'package:flutter/foundation.dart';
import '../../../core/error/app_exception.dart';
import '../model/menu_item_model.dart';
import '../model/shop_model.dart';
import '../repository/shop_repository.dart';

class CreateShopViewModel extends ChangeNotifier {
  final ShopRepository _repository;

  CreateShopViewModel(this._repository);

  bool _isSubmitting = false;
  String? _errorMessage;

  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<ShopModel?> submit({
    required String name,
    required String address,
    required double latitude,
    required double longitude,
    String? description,
    String? hours,
    String? coverUrl,
    List<MenuItemModel> menu = const [],
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _repository.registerShop(
        name: name,
        address: address,
        latitude: latitude,
        longitude: longitude,
        description: description,
        hours: hours,
        coverUrl: coverUrl,
        menu: menu,
      );
    } on AppException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'Không thể đăng ký cửa hàng lúc này.';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}