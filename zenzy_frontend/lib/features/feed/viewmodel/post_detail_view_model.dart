import 'package:flutter/foundation.dart';
import '../model/comment_model.dart';
import '../model/post_model.dart';
import '../repository/post_repository.dart';

class PostDetailViewModel extends ChangeNotifier {
  final PostRepository _repository;

  PostDetailViewModel(this._repository);

  bool _isLoading = false;
  bool _isSendingComment = false;
  PostModel? _post;
  List<CommentModel> _comments = [];

  bool get isLoading => _isLoading;
  bool get isSendingComment => _isSendingComment;
  PostModel? get post => _post;
  List<CommentModel> get comments => _comments;

  Future<void> load(String postId, {PostModel? initial}) async {
    if (initial != null) _post = initial;
    _isLoading = true;
    notifyListeners();

    try {
      _post = await _repository.getPostDetail(postId);
      _comments = await _repository.getComments(postId);
    } catch (_) {
      // Giữ dữ liệu hiện có
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendComment(String postId, String text) async {
    if (text.trim().isEmpty) return false;
    _isSendingComment = true;
    notifyListeners();

    try {
      final added = await _repository.addComment(postId, text.trim());
      _comments.insert(0, added);
      if (_post != null) {
        _post = _post!.copyWith(commentCount: _post!.commentCount + 1);
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      _isSendingComment = false;
      notifyListeners();
    }
  }
}