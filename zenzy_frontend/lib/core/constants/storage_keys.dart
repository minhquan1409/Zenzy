class StorageKeys {
  StorageKeys._();

  // Tier 1: Secure Storage (JWT Tokens)
  static const String accessToken = 'zenzy_access_token';
  static const String refreshToken = 'zenzy_refresh_token';

  // Tier 2: Shared Preferences (App Settings & Flags)
  static const String ghostMode = 'zenzy_ghost_mode';
  static const String sharingEnabled = 'zenzy_sharing_enabled';
  static const String themeMode = 'zenzy_theme_mode';
  static const String localeCode = 'zenzy_locale_code';
  static const String isFirstLaunch = 'zenzy_is_first_launch';
}