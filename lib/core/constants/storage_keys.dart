/// File ini berisi semua keys yang digunakan untuk menyimpan data
/// di local storage (SharedPreferences).
class StorageKeys {
  // Private constructor untuk prevent instantiation
  StorageKeys._();

  // Auth Keys
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String userRole = 'user_role';
  static const String userName = 'user_name';
  static const String userEmail = 'user_email';
  static const String userPhone = 'user_phone';

  // Session Keys
  static const String isLoggedIn = 'is_logged_in';
  static const String rememberMe = 'remember_me';
  static const String lastLoginTime = 'last_login_time';
  static const String sessionExpiry = 'session_expiry';
  static const String hasShownWelcome =
      'has_shown_welcome'; // Track if welcome notification was shown

  // Settings Keys
  static const String isDarkMode = 'is_dark_mode';
  static const String language = 'language';
  static const String notificationsEnabled = 'notifications_enabled';
}
