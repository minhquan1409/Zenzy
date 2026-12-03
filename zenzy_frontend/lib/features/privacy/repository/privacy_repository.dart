import '../../../services/preferences_service.dart';
import '../../auth/model/user_model.dart';
import '../service/privacy_api_service.dart';

class PrivacyRepository {
  final PrivacyApiService _apiService;
  final PreferencesService _prefs;

  PrivacyRepository(this._apiService, this._prefs);

  Future<PrivacySettings> fetchPrivacy() async {
    final settings = await _apiService.getPrivacySettings();
    await _syncLocalPrefs(settings);
    return settings;
  }

  Future<PrivacySettings> updatePrivacy({
    bool? ghostMode,
    bool? sharingEnabled,
    String? audience,
    DateTime? shareUntil,
    bool clearShareUntil = false,
    bool? precise,
    List<String>? hiddenFrom,
    bool? discoverable,
  }) async {
    final payload = <String, dynamic>{};
    if (ghostMode != null) payload['ghost_mode'] = ghostMode;
    if (sharingEnabled != null) payload['sharing_enabled'] = sharingEnabled;
    if (audience != null) payload['audience'] = audience;
    if (clearShareUntil) {
      payload['share_until'] = null;
    } else if (shareUntil != null) {
      payload['share_until'] = shareUntil.toUtc().toIso8601String();
    }
    if (precise != null) payload['precise'] = precise;
    if (hiddenFrom != null) payload['hidden_from'] = hiddenFrom;
    if (discoverable != null) payload['discoverable'] = discoverable;

    final updated = await _apiService.updatePrivacySettings(payload);
    await _syncLocalPrefs(updated);
    return updated;
  }

  Future<void> _syncLocalPrefs(PrivacySettings settings) async {
    await _prefs.setGhostMode(settings.ghostMode);
    await _prefs.setSharingEnabled(settings.sharingEnabled);
  }
}