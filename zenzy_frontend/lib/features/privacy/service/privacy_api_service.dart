import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../auth/model/user_model.dart';

class PrivacyApiService {
  final ApiClient _apiClient;

  PrivacyApiService(this._apiClient);

  Future<PrivacySettings> getPrivacySettings() async {
    final res = await _apiClient.get(ApiEndpoints.privacy);
    return PrivacySettings.fromJson(res.data ?? const {});
  }

  Future<PrivacySettings> updatePrivacySettings(
    Map<String, dynamic> payload,
  ) async {
    final res = await _apiClient.put(
      ApiEndpoints.privacy,
      data: payload,
    );
    return PrivacySettings.fromJson(res.data ?? const {});
  }
}