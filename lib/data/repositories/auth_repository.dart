import '../../models/user_model.dart';

/// Auth Repository Interface
///
/// Interface untuk authentication repository.
/// Mendefinisikan contract untuk auth operations.
abstract class AuthRepository {
  /// Login dengan username dan password
  Future<UserModel> login(String username, String password);

  /// Register pekerja baru
  Future<UserModel> registerPekerja({
    required String namaLengkap,
    required String username,
    required String password,
    String? email,
    String? noTelepon,
  });

  /// Send password reset email when email reset flow is enabled.
  Future<void> sendPasswordResetEmail(String email);

  /// Reset password dengan token
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  });

  /// Find active pekerja by phone for owner-assisted password reset.
  Future<UserModel> findUserByPhone(String noTelepon);

  /// Reset password directly for a user ID.
  Future<void> resetPasswordByUserId({
    required String userId,
    required String newPassword,
  });

  /// Logout
  Future<void> logout();

  /// Check if user is logged in
  Future<bool> isLoggedIn();

  /// Get current user
  Future<UserModel?> getCurrentUser();

  /// Refresh token
  Future<void> refreshToken();
}
