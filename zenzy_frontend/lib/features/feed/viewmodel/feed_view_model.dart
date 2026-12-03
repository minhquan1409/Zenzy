import 'package:flutter/foundation.dart';
import '../../../core/error/app_exception.dart';
import '../model/post_model.dart';
import '../repository/post_repository.dart';

class FeedViewModel extends ChangeNotifier {
  final PostRepository _repository;

  FeedViewModel(this._repository);

  String _selectedFeed = 'FOR_YOU'; // 'FOR_YOU' | 'FOLLOWING' | 'NEARBY'
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  List<PostModel> _posts = [];
  String? _nextCursor;

  double? _lastLat;
  double? _lastLng;

  String get selectedFeed => _selectedFeed;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  List<PostModel> get posts => _posts;
  bool get hasMore => _nextCursor != null;

  Future<void> loadFeed({
    String? feed,
    double? latitude,
    double? longitude,
  }) async {
    if (feed != null) _selectedFeed = feed;
    if (latitude != null) _lastLat = latitude;
    if (longitude != null) _lastLng = longitude;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repository.getFeed(
        feed: _selectedFeed,
        latitude: _selectedFeed == 'NEARBY' ? _lastLat : null,
        longitude: _selectedFeed == 'NEARBY' ? _lastLng : null,
      );
      _posts = res.items;
      _nextCursor = res.nextCursor;
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Không thể tải bảng tin lúc này.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || _nextCursor == null) return;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final res = await _repository.getFeed(
        feed: _selectedFeed,
        latitude: _selectedFeed == 'NEARBY' ? _lastLat : null,
        longitude: _selectedFeed == 'NEARBY' ? _lastLng : null,
        cursor: _nextCursor,
      );
      _posts.addAll(res.items);
      _nextCursor = res.nextCursor;
    } catch (_) {
      // Bỏ qua lỗi load thêm
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  void prependPost(PostModel post) {
    _posts.insert(0, post);
    notifyListeners();
  }

  Future<void> toggleLike(PostModel post) async {
    final idx = _posts.indexWhere((p) => p.id == post.id);
    if (idx == -1) return;

    final nextLiked = !post.likedByMe;
    final nextCount = post.likeCount + (nextLiked ? 1 : -1);
    _posts[idx] = post.copyWith(
      likedByMe: nextLiked,
      likeCount: nextCount < 0 ? 0 : nextCount,
    );
    notifyListeners();

    try {
      await _repository.setLike(post.id, nextLiked);
    } catch (_) {
      _posts[idx] = post;
      notifyListeners();
    }
  }

  Future<void> toggleSave(PostModel post) async {
    final idx = _posts.indexWhere((p) => p.id == post.id);
    if (idx == -1) return;

    final nextSaved = !post.savedByMe;
    _posts[idx] = post.copyWith(savedByMe: nextSaved);
    notifyListeners();

    try {
      await _repository.setSave(post.id, nextSaved);
    } catch (_) {
      _posts[idx] = post;
      notifyListeners();
    }
  }

  Future<bool> deletePost(String postId) async {
    try {
      await _repository.deletePost(postId);
      _posts.removeWhere((p) => p.id == postId);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }
  
  Future<bool> editPost(String postId, String newText) async {
    try {
      final updated = await _repository.editPost(postId, newText.trim());
      final idx = _posts.indexWhere((p) => p.id == postId);
      if (idx != -1) {
        _posts[idx] = updated;
        notifyListeners();
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}