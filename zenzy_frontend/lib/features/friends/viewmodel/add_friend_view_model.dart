import 'package:flutter/foundation.dart';
import '../model/friend_model.dart';
import '../repository/friend_repository.dart';

class AddFriendViewModel extends ChangeNotifier {
  final FriendRepository _repository;

  AddFriendViewModel(this._repository);

  bool _isSearching = false;
  List<FriendModel> _results = [];

  bool get isSearching => _isSearching;
  List<FriendModel> get results => _results;

  Future<void> search(String query) async {
    final q = query.trim();
    if (q.length < 3) { // BẮT BUỘC SỬA: Đổi từ q.isEmpty thành q.length < 3
      _results = [];
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      _results = await _repository.searchUsers(q);
    } catch (_) {
      _results = [];
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }
  Future<bool> sendRequest(String userId) async {
    try {
      await _repository.sendFriendRequest(userId);
      final idx = _results.indexWhere((u) => u.id == userId);
      if (idx != -1) {
        _results[idx] = _results[idx].copyWith(friendshipStatus: 'REQUEST_SENT');
        notifyListeners();
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}