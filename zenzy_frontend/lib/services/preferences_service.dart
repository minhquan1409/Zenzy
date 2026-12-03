import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/storage_keys.dart';

class PreferencesService {
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  bool get ghostMode => _prefs.getBool(StorageKeys.ghostMode) ?? false;
  Future<void> setGhostMode(bool value) =>
      _prefs.setBool(StorageKeys.ghostMode, value);

  bool get sharingEnabled =>
      _prefs.getBool(StorageKeys.sharingEnabled) ?? false;
  Future<void> setSharingEnabled(bool value) =>
      _prefs.setBool(StorageKeys.sharingEnabled, value);

  String get localeCode => _prefs.getString(StorageKeys.localeCode) ?? 'vi';
  Future<void> setLocaleCode(String code) =>
      _prefs.setString(StorageKeys.localeCode, code);

  bool get isFirstLaunch => _prefs.getBool(StorageKeys.isFirstLaunch) ?? true;
  Future<void> setFirstLaunch(bool value) =>
      _prefs.setBool(StorageKeys.isFirstLaunch, value);
}