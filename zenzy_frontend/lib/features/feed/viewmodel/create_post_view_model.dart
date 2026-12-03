import 'package:flutter/foundation.dart';
import '../../../core/error/app_exception.dart';
import '../model/post_model.dart';
import '../repository/post_repository.dart';

class CreatePostViewModel extends ChangeNotifier {
  final PostRepository _repository;

  CreatePostViewModel(this._repository);

  bool _isSubmitting = false;
  String? _errorMessage;

  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<PostModel?> submit({
    String? text,
    List<String> photoUrls = const [],
    String? placeName,
    double? latitude,
    double? longitude,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _repository.createPost(
        text: text,
        photoUrls: photoUrls,
        placeName: placeName,
        latitude: latitude,
        longitude: longitude,
      );
    } on AppException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'Không thể đăng bài viết lúc này.';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}