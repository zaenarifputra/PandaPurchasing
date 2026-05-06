import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_repository.dart';
import '../../models/user_model.dart';
import '../services/supabase_service.dart';
import '../services/storage_service.dart';
import '../services/session_service.dart';

/// Auth Repository Implementation
///
/// Implementasi dari AuthRepository interface.
/// Handle semua business logic untuk authentication.
class AuthRepositoryImpl implements AuthRepository {
  final SupabaseService _supabaseService;
  final StorageService _storageService;
  final SessionService _sessionService;

  AuthRepositoryImpl({
    required SupabaseService supabaseService,
    required StorageService storageService,
    required SessionService sessionService,
  }) : _supabaseService = supabaseService,
       _storageService = storageService,
       _sessionService = sessionService;

  @override
  Future<UserModel> login(String username, String password) async {
    try {
      // 1. Get user by username dari database
      final userData = await _supabaseService.getUserByUsername(username);

      if (userData == null) {
        throw Exception('Username tidak ditemukan');
      }

      // 2. Get email dari user data
      final email = userData['email'] as String?;

      if (email == null || email.isEmpty) {
        throw Exception('User tidak memiliki email. Hubungi admin.');
      }

      // 3. Login dengan email dan password
      final authResponse = await _supabaseService.signInWithPassword(
        email: email,
        password: password,
      );

      if (authResponse.user == null) {
        throw Exception('Login gagal');
      }

      // 4. Get access token dan refresh token
      final accessToken = authResponse.session?.accessToken ?? '';
      final refreshToken = authResponse.session?.refreshToken ?? '';

      // 5. Create session
      await _sessionService.createSession(
        userId: authResponse.user!.id,
        accessToken: accessToken,
        refreshToken: refreshToken,
        rememberMe: true,
      );

      // 6. Convert to UserModel
      final user = UserModel.fromJson(userData);

      return user;
    } on AuthException catch (e) {
      throw Exception('Login gagal: ${e.message}');
    } catch (e) {
      throw Exception('Login gagal: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> registerPekerja({
    required String namaLengkap,
    required String username,
    required String password,
    String? email,
    String? noTelepon,
  }) async {
    try {
      // 1. Validasi username belum digunakan
      final isUsernameExists = await _supabaseService.isUsernameExists(
        username,
      );
      if (isUsernameExists) {
        throw Exception('Username sudah digunakan');
      }

      // 2. Validasi email belum digunakan (jika ada)
      if (email != null && email.isNotEmpty) {
        final isEmailExists = await _supabaseService.isEmailExists(email);
        if (isEmailExists) {
          throw Exception('Email sudah digunakan');
        }
      }

      // 3. Generate email jika tidak ada (untuk Supabase auth)
      final userEmail = email ?? '$username@pandapurchasing.local';

      // 4. Register ke Supabase Auth
      final authResponse = await _supabaseService.signUp(
        email: userEmail,
        password: password,
        data: {'username': username, 'nama_lengkap': namaLengkap},
      );

      if (authResponse.user == null) {
        throw Exception('Registrasi gagal');
      }

      // 5. Insert user data ke database
      final userData = await _supabaseService.insertUser({
        'id': authResponse.user!.id,
        'username': username,
        'nama_lengkap': namaLengkap,
        'email': email,
        'no_telepon': noTelepon,
        'role': 'pekerja',
        'is_active': true,
        'created_at': DateTime.now().toIso8601String(),
      });

      // 6. Get access token dan refresh token
      final accessToken = authResponse.session?.accessToken ?? '';
      final refreshToken = authResponse.session?.refreshToken ?? '';

      // 7. Create session
      await _sessionService.createSession(
        userId: authResponse.user!.id,
        accessToken: accessToken,
        refreshToken: refreshToken,
        rememberMe: true,
      );

      // 8. Convert to UserModel
      final user = UserModel.fromJson(userData);

      return user;
    } on AuthException catch (e) {
      throw Exception('Registrasi gagal: ${e.message}');
    } catch (e) {
      throw Exception('Registrasi gagal: ${e.toString()}');
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _supabaseService.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      throw Exception('Gagal mengirim email: ${e.message}');
    } catch (e) {
      throw Exception('Gagal mengirim email: ${e.toString()}');
    }
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      // Note: Token handling akan dilakukan oleh Supabase
      // User akan diarahkan ke app dengan token di URL
      // Kita hanya perlu update password
      await _supabaseService.updatePassword(newPassword);
    } on AuthException catch (e) {
      throw Exception('Reset password gagal: ${e.message}');
    } catch (e) {
      throw Exception('Reset password gagal: ${e.toString()}');
    }
  }

  @override
  Future<void> logout() async {
    try {
      // 1. Sign out dari Supabase
      await _supabaseService.signOut();

      // 2. Clear session
      await _sessionService.clearSession();
    } catch (e) {
      // Tetap clear session meskipun sign out gagal
      await _sessionService.clearSession();
      rethrow;
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    try {
      // Check session validity
      return await _sessionService.isSessionValid();
    } catch (e) {
      return false;
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      // 1. Get user ID dari storage
      final userId = await _storageService.getUserId();

      if (userId == null) {
        return null;
      }

      // 2. Get user data dari database
      final userData = await _supabaseService.getUserById(userId);

      if (userData == null) {
        return null;
      }

      // 3. Convert to UserModel
      return UserModel.fromJson(userData);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> refreshToken() async {
    try {
      // Supabase akan auto-refresh token
      // Kita hanya perlu refresh session expiry
      await _sessionService.refreshSession();
    } catch (e) {
      rethrow;
    }
  }
}
