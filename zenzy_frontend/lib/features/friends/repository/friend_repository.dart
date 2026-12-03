import '../model/friend_model.dart';
import '../model/friend_request_model.dart';
import '../service/friend_api_service.dart';

class FriendRepository {
  final FriendApiService _apiService;

  FriendRepository(this._apiService);

  Future<List<FriendModel>> getFriends() => _apiService.getFriends();

  Future<void> removeFriend(String friendId) =>
      _apiService.removeFriend(friendId);

  Future<List<FriendRequestModel>> getIncomingRequests() =>
      _apiService.getIncomingRequests();

  Future<void> sendFriendRequest(String toUserId) =>
      _apiService.sendFriendRequest(toUserId);

  Future<void> respondRequest(String requestId, String action) =>
      _apiService.respondRequest(requestId, action);

  Future<List<FriendModel>> searchUsers(String query) =>
      _apiService.searchUsers(query);
}