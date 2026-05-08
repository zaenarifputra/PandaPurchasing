import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/storage_keys.dart';

/// Storage Service
///
/// Service untuk handle local storage menggunakan SharedPreferences.
/// Menyediakan methods untuk save, get, dan delete data.
class StorageService {
  // Singleton pattern
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;

  /// Initialize SharedPreferences
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Ensure prefs is initialized
  Future<SharedPreferences> get prefs async {
    if (_prefs == null) {
      await init();
    }
    return _prefs!;
  }

  // ==================== STRING METHODS ====================

  /// Save string value
  Future<bool> setString(String key, String value) async {
    final p = await prefs;
    return await p.setString(key, value);
  }

  /// Get string value
  Future<String?> getString(String key) async {
    final p = await prefs;
    return p.getString(key);
  }

  // ==================== BOOL METHODS ====================

  /// Save bool value
  Future<bool> setBool(String key, bool value) async {
    final p = await prefs;
    return await p.setBool(key, value);
  }

  /// Get bool value
  Future<bool?> getBool(String key) async {
    final p = await prefs;
    return p.getBool(key);
  }

  // ==================== INT METHODS ====================

  /// Save int value
  Future<bool> setInt(String key, int value) async {
    final p = await prefs;
    return await p.setInt(key, value);
  }

  /// Get int value
  Future<int?> getInt(String key) async {
    final p = await prefs;
    return p.getInt(key);
  }

  // ==================== DOUBLE METHODS ====================

  /// Save double value
  Future<bool> setDouble(String key, double value) async {
    final p = await prefs;
    return await p.setDouble(key, value);
  }

  /// Get double value
  Future<double?> getDouble(String key) async {
    final p = await prefs;
    return p.getDouble(key);
  }

  // ==================== LIST METHODS ====================

  /// Save string list
  Future<bool> setStringList(String key, List<String> value) async {
    final p = await prefs;
    return await p.setStringList(key, value);
  }

  /// Get string list
  Future<List<String>?> getStringList(String key) async {
    final p = await prefs;
    return p.getStringList(key);
  }

  // ==================== REMOVE METHODS ====================

  /// Remove value by key
  Future<bool> remove(String key) async {
    final p = await prefs;
    return await p.remove(key);
  }

  /// Clear all data
  Future<bool> clear() async {
    final p = await prefs;
    return await p.clear();
  }

  /// Check if key exists
  Future<bool> containsKey(String key) async {
    final p = await prefs;
    return p.containsKey(key);
  }

  // ==================== AUTH SPECIFIC METHODS ====================

  /// Save access token
  Future<bool> saveAccessToken(String token) async {
    return await setString(StorageKeys.accessToken, token);
  }

  /// Get access token
  Future<String?> getAccessToken() async {
    return await getString(StorageKeys.accessToken);
  }

  /// Save refresh token
  Future<bool> saveRefreshToken(String token) async {
    return await setString(StorageKeys.refreshToken, token);
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    return await getString(StorageKeys.refreshToken);
  }

  /// Save user ID
  Future<bool> saveUserId(String userId) async {
    return await setString(StorageKeys.userId, userId);
  }

  /// Get user ID
  Future<String?> getUserId() async {
    return await getString(StorageKeys.userId);
  }

  /// Save login status
  Future<bool> saveLoginStatus(bool isLoggedIn) async {
    return await setBool(StorageKeys.isLoggedIn, isLoggedIn);
  }

  /// Get login status
  Future<bool> getLoginStatus() async {
    return await getBool(StorageKeys.isLoggedIn) ?? false;
  }

  /// Clear all auth data
  Future<void> clearAuthData() async {
    await remove(StorageKeys.accessToken);
    await remove(StorageKeys.refreshToken);
    await remove(StorageKeys.userId);
    await remove(StorageKeys.userRole);
    await remove(StorageKeys.userName);
    await remove(StorageKeys.userEmail);
    await remove(StorageKeys.userPhone);
    await remove(StorageKeys.isLoggedIn);
    await remove(StorageKeys.lastLoginTime);
    await remove(StorageKeys.sessionExpiry);
    await remove(StorageKeys.hasShownWelcome); // Clear welcome flag on logout
  }
}
