import 'package:flutter/foundation.dart';
import '../model/friend_model.dart';
import '../model/friend_request_model.dart';
import '../repository/friend_repository.dart';

class FriendsViewModel extends ChangeNotifier {
  final FriendRepository _repository;

  FriendsViewModel(this._repository);

  bool _isLoading = false;
  List<FriendModel> _friends = [];
  List<FriendRequestModel> _requests = [];

  bool get isLoading => _isLoading;
  List<FriendModel> get friends => _friends;
  List<FriendRequestModel> get requests => _requests;

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();

    try {
      _friends = await _repository.getFriends();
      _requests = await _repository.getIncomingRequests();
    } catch (_) {
      // Giữ danh sách hiện tại
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> respondRequest(String requestId, bool accept) async {
    try {
      await _repository.respondRequest(
        requestId,
        accept ? 'ACCEPT' : 'DECLINE',
      );
      _requests.removeWhere((r) => r.id == requestId);
      if (accept) {
        _friends = await _repository.getFriends();
      }
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> unfriend(String friendId) async {
    try {
      await _repository.removeFriend(friendId);
      _friends.removeWhere((f) => f.id == friendId);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }
}