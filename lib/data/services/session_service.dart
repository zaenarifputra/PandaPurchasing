import 'storage_service.dart';
import '../../core/constants/storage_keys.dart';

/// Session Service
///
/// Service untuk handle session management.
/// Mengelola session timeout, remember me, dan session validation.
class SessionService {
  final StorageService _storageService;

  SessionService({required StorageService storageService})
    : _storageService = storageService;

  // Session duration (default 7 days)
  static const Duration sessionDuration = Duration(days: 7);

  /// Create new session
  Future<void> createSession({
    required String userId,
    required String accessToken,
    required String refreshToken,
    bool rememberMe = false,
  }) async {
    // Save tokens
    await _storageService.saveAccessToken(accessToken);
    await _storageService.saveRefreshToken(refreshToken);
    await _storageService.saveUserId(userId);

    // Save login status
    await _storageService.saveLoginStatus(true);

    // Save remember me
    await _storageService.setBool(StorageKeys.rememberMe, rememberMe);

    // Save last login time
    final now = DateTime.now().millisecondsSinceEpoch;
    await _storageService.setInt(StorageKeys.lastLoginTime, now);

    // Calculate and save session expiry
    final expiry = DateTime.now().add(sessionDuration).millisecondsSinceEpoch;
    await _storageService.setInt(StorageKeys.sessionExpiry, expiry);
  }

  /// Check if session is valid
  Future<bool> isSessionValid() async {
    // Check if logged in
    final isLoggedIn = await _storageService.getLoginStatus();
    if (!isLoggedIn) return false;

    // Check if remember me is enabled
    final rememberMe =
        await _storageService.getBool(StorageKeys.rememberMe) ?? false;
    if (rememberMe) {
      // If remember me, session never expires
      return true;
    }

    // Check session expiry
    final expiry = await _storageService.getInt(StorageKeys.sessionExpiry);
    if (expiry == null) return false;

    final now = DateTime.now().millisecondsSinceEpoch;
    return now < expiry;
  }

  /// Refresh session (extend expiry)
  Future<void> refreshSession() async {
    final expiry = DateTime.now().add(sessionDuration).millisecondsSinceEpoch;
    await _storageService.setInt(StorageKeys.sessionExpiry, expiry);
  }

  /// Get session info
  Future<Map<String, dynamic>> getSessionInfo() async {
    final userId = await _storageService.getUserId();
    final accessToken = await _storageService.getAccessToken();
    final refreshToken = await _storageService.getRefreshToken();
    final isLoggedIn = await _storageService.getLoginStatus();
    final rememberMe =
        await _storageService.getBool(StorageKeys.rememberMe) ?? false;
    final lastLoginTime = await _storageService.getInt(
      StorageKeys.lastLoginTime,
    );
    final sessionExpiry = await _storageService.getInt(
      StorageKeys.sessionExpiry,
    );

    return {
      'userId': userId,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'isLoggedIn': isLoggedIn,
      'rememberMe': rememberMe,
      'lastLoginTime':
          lastLoginTime != null
              ? DateTime.fromMillisecondsSinceEpoch(lastLoginTime)
              : null,
      'sessionExpiry':
          sessionExpiry != null
              ? DateTime.fromMillisecondsSinceEpoch(sessionExpiry)
              : null,
    };
  }

  /// Clear session
  Future<void> clearSession() async {
    await _storageService.clearAuthData();
  }

  /// Get remaining session time
  Future<Duration?> getRemainingSessionTime() async {
    final expiry = await _storageService.getInt(StorageKeys.sessionExpiry);
    if (expiry == null) return null;

    final now = DateTime.now().millisecondsSinceEpoch;
    final remaining = expiry - now;

    if (remaining <= 0) return Duration.zero;

    return Duration(milliseconds: remaining);
  }

  /// Check if session is about to expire (less than 1 hour)
  Future<bool> isSessionAboutToExpire() async {
    final remaining = await getRemainingSessionTime();
    if (remaining == null) return false;

    return remaining.inHours < 1;
  }
}
