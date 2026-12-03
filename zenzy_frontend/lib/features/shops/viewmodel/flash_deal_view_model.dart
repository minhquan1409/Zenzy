import 'package:flutter/foundation.dart';
import '../../../core/error/app_exception.dart';
import '../model/flash_deal_model.dart';
import '../repository/shop_repository.dart';

class FlashDealViewModel extends ChangeNotifier {
  final ShopRepository _repository;

  FlashDealViewModel(this._repository);

  bool _isSubmitting = false;
  String? _errorMessage;

  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<FlashDealModel?> createDeal({
    required String shopId,
    required String title,
    required String discount,
    DateTime? startTime,
    required DateTime endTime,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _repository.createFlashDeal(
        shopId: shopId,
        title: title,
        discount: discount,
        startTime: startTime,
        endTime: endTime,
      );
    } on AppException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'Không thể tạo Flash Deal lúc này.';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}