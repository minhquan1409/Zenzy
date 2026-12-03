import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../model/friend_model.dart';
import '../model/friend_request_model.dart';

class FriendApiService {
  final ApiClient _apiClient;

  FriendApiService(this._apiClient);

  Future<List<FriendModel>> getFriends() async {
    final response = await _apiClient.dio.get(
      ApiEndpoints.friends,
    );
    final list = (response.data?['items'] ?? response.data?['data'] ?? [])
        as List<dynamic>;
    return list
        .map((e) => FriendModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> removeFriend(String friendId) async {
    await _apiClient.dio.delete(ApiEndpoints.removeFriend(friendId));
  }

  Future<List<FriendRequestModel>> getIncomingRequests() async {
      // SỬA LẠI: Gọi GET /friends?status=PENDING thay vì GET /friends/requests
      final response = await _apiClient.dio.get<dynamic>(
        ApiEndpoints.friends,
        queryParameters: {'status': 'PENDING'},
      );
      
      final raw = response.data ?? const <String, dynamic>{};
      final list = (raw['items'] ?? raw['data'] ?? []) as List<dynamic>;
      
      // Lọc lấy các lời mời INCOMING (người khác gửi cho mình)
      return list
          .map((e) => e as Map<String, dynamic>)
          .where((e) => e['direction'] == 'INCOMING' || e['direction'] == null)
          .map((e) => FriendRequestModel.fromJson(e))
          .toList();
  }

  Future<void> sendFriendRequest(String toUserId) async {
    await _apiClient.dio.post(
      ApiEndpoints.friendRequests,
      data: {'receiver_id': toUserId}, 
    );
  }

  Future<void> respondRequest(String requestId, String action) async {
    // action: 'ACCEPT' | 'DECLINE'
    await _apiClient.dio.patch(
      ApiEndpoints.respondFriendRequest(requestId),
      data: {'action': action},
    );
  }

  Future<List<FriendModel>> searchUsers(String query) async {
    // Ép cứng endpoint '/users' (kèm theo tham số 'username')
    final response = await _apiClient.dio.get<dynamic>(
      '/users',
      queryParameters: {'username': query},
    );
    
    final raw = response.data;


    List<dynamic> list = [];
    if (raw is Map) {
      if (raw['items'] is List) {
        list = raw['items'] as List;
      } else if (raw['data'] is List) {
        list = raw['data'] as List;
      } else if (raw['data'] is Map && raw['data']['items'] is List) {
        list = raw['data']['items'] as List;
      }
    } else if (raw is List) {
      list = raw;
    }
    
    return list
        .map((e) => FriendModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

}