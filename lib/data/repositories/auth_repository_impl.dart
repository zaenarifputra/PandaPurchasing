import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_repository.dart';
import '../../models/user_model.dart';
import '../services/supabase_service.dart';
import '../services/storage_service.dart';
import '../services/session_service.dart';

/// Auth Repository Implementation
///
/// Implementasi dari AuthRepository interface.
/// Menggunakan Supabase Auth resmi untuk autentikasi.
/// User memasukkan username + password, email di-generate otomatis
/// sebagai {username}@pandapurchasing.com (internal, user tidak lihat).
class AuthRepositoryImpl implements AuthRepository {
  final SupabaseService _supabaseService;
  final StorageService _storageService;
  final SessionService _sessionService;

  /// Domain email internal untuk Supabase Auth
  static const String _emailDomain = 'pandapurchasing.com';

  AuthRepositoryImpl({
    required SupabaseService supabaseService,
    required StorageService storageService,
    required SessionService sessionService,
  }) : _supabaseService = supabaseService,
       _storageService = storageService,
       _sessionService = sessionService;

  /// Generate email internal dari username
  String _generateEmail(String username) => '$username@$_emailDomain';

  @override
  Future<UserModel> login(String username, String password) async {
    try {
      debugPrint('[AUTH] Step 1: Mencari user "$username" di database...');
      // 1. Cek user di database terlebih dahulu
      final userData = await _supabaseService.getUserByUsername(username);

      if (userData == null) {
        debugPrint('[AUTH] Step 1 FAILED: Username "$username" tidak ditemukan');
        throw Exception('Username tidak ditemukan');
      }
      debugPrint('[AUTH] Step 1 OK: User ditemukan — id=${userData['id']}, role=${userData['role']}');

      // 2. Check if user is active
      final isActive = userData['is_active'] as bool? ?? false;
      if (!isActive) {
        debugPrint('[AUTH] Step 2 FAILED: User tidak aktif');
        throw Exception('Akun Anda tidak aktif. Hubungi admin.');
      }
      debugPrint('[AUTH] Step 2 OK: User aktif');

      // 3. Generate email internal dari username
      final email = _generateEmail(username);
      debugPrint('[AUTH] Step 3: Email internal = $email');

      // 4. Login dengan Supabase Auth
      debugPrint('[AUTH] Step 4: Signing in with Supabase Auth...');
      final authResponse = await _supabaseService.signInWithPassword(
        email: email,
        password: password,
      );

      if (authResponse.user == null) {
        debugPrint('[AUTH] Step 4 FAILED: authResponse.user is null');
        throw Exception('Login gagal');
      }
      debugPrint('[AUTH] Step 4 OK: Auth berhasil, uid=${authResponse.user!.id}');

      // 5. Create local session
      final accessToken = authResponse.session?.accessToken ?? '';
      final refreshToken = authResponse.session?.refreshToken ?? '';
      debugPrint('[AUTH] Step 5: Creating local session...');

      await _sessionService.createSession(
        userId: authResponse.user!.id,
        accessToken: accessToken,
        refreshToken: refreshToken,
        rememberMe: true,
      );
      debugPrint('[AUTH] Step 5 OK: Local session created');

      // 6. Convert to UserModel — SAFE CASTING
      final user = UserModel(
        id: userData['id']?.toString() ?? authResponse.user!.id,
        username: userData['username']?.toString() ?? username,
        role: userData['role']?.toString() ?? 'pekerja',
        namaLengkap: userData['nama_lengkap']?.toString() ?? '',
        isActive: isActive,
        createdAt: _parseDateTime(userData['created_at']),
        updatedAt: _parseDateTime(userData['updated_at']),
      );

      debugPrint('[AUTH] Step 6 OK: Login sukses — ${user.username} (${user.role})');
      return user;
    } on AuthException catch (e) {
      debugPrint('[AUTH] AuthException: ${e.message} (statusCode: ${e.statusCode})');
      // Handle Supabase Auth specific errors
      if (e.message.contains('Invalid login credentials')) {
        throw Exception('Username atau password salah');
      }
      if (e.message.contains('Email not confirmed')) {
        throw Exception('Akun belum dikonfirmasi');
      }
      throw Exception('Login gagal: ${e.message}');
    } catch (e) {
      debugPrint('[AUTH] Unexpected error: ${e.runtimeType} — $e');
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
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

      // 2. Generate email internal untuk Supabase Auth
      final userEmail = _generateEmail(username);

      // 3. Register ke Supabase Auth
      final authResponse = await _supabaseService.signUp(
        email: userEmail,
        password: password,
        data: {'username': username, 'nama_lengkap': namaLengkap},
      );

      if (authResponse.user == null) {
        throw Exception('Registrasi gagal');
      }

      // 4. Insert user data ke public.users
      final userData = await _supabaseService.insertUser({
        'id': authResponse.user!.id,
        'username': username,
        'password_hash': 'managed_by_supabase_auth',
        'nama_lengkap': namaLengkap,
        'role': 'pekerja',
        'is_active': true,
      });

      // 5. Create local session
      final accessToken = authResponse.session?.accessToken ?? '';
      final refreshToken = authResponse.session?.refreshToken ?? '';

      await _sessionService.createSession(
        userId: authResponse.user!.id,
        accessToken: accessToken,
        refreshToken: refreshToken,
        rememberMe: true,
      );

      // 6. Convert to UserModel — SAFE CASTING
      final user = UserModel(
        id: userData['id']?.toString() ?? authResponse.user!.id,
        username: userData['username']?.toString() ?? username,
        role: userData['role']?.toString() ?? 'pekerja',
        namaLengkap: userData['nama_lengkap']?.toString() ?? namaLengkap,
        isActive: userData['is_active'] as bool? ?? true,
        createdAt: _parseDateTime(userData['created_at']),
        updatedAt: _parseDateTime(userData['updated_at']),
      );

      return user;
    } on AuthException catch (e) {
      if (e.message.contains('already registered')) {
        throw Exception('Username sudah terdaftar');
      }
      throw Exception('Registrasi gagal: ${e.message}');
    } catch (e) {
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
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
      // 1. Sign out dari Supabase Auth
      await _supabaseService.signOut();
    } catch (e) {
      // Lanjut clear session meskipun sign out gagal
    } finally {
      // 2. Always clear local session
      await _sessionService.clearSession();
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    try {
      // Cek Supabase session yang aktif
      final session = _supabaseService.currentSession;
      if (session != null) {
        return true;
      }

      // Fallback: cek local session
      return await _sessionService.isSessionValid();
    } catch (e) {
      return false;
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      // 1. Coba ambil user ID dari Supabase Auth session
      String? userId;
      
      final authUser = _supabaseService.currentUser;
      if (authUser != null) {
        userId = authUser.id;
      } else {
        // Fallback: ambil dari local storage
        userId = await _storageService.getUserId();
      }

      if (userId == null) {
        return null;
      }

      // 2. Get user profile dari database
      final userData = await _supabaseService.getUserById(userId);

      if (userData == null) {
        return null;
      }

      // 3. Convert to UserModel — SAFE CASTING
      return UserModel(
        id: userData['id']?.toString() ?? userId,
        username: userData['username']?.toString() ?? '',
        role: userData['role']?.toString() ?? 'pekerja',
        namaLengkap: userData['nama_lengkap']?.toString() ?? '',
        isActive: userData['is_active'] as bool? ?? true,
        createdAt: _parseDateTime(userData['created_at']),
        updatedAt: _parseDateTime(userData['updated_at']),
      );
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> refreshToken() async {
    try {
      // Supabase auto-refresh token, kita hanya perlu refresh local session
      await _sessionService.refreshSession();
    } catch (e) {
      rethrow;
    }
  }

  // Helper method to safely parse DateTime
  DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    try {
      if (value is String) {
        return DateTime.parse(value);
      }
      return DateTime.now();
    } catch (e) {
      return DateTime.now();
    }
  }
}
