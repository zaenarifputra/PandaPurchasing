import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_repository.dart';
import '../../core/constants/storage_keys.dart';
import '../../models/user_model.dart';
import '../services/supabase_service.dart';
import '../services/storage_service.dart';
import '../services/session_service.dart';

/// Auth repository berbasis Supabase Auth.
///
/// Login memakai nomor HP atau username.
class AuthRepositoryImpl implements AuthRepository {
  final SupabaseService _supabaseService;
  final StorageService _storageService;
  final SessionService _sessionService;

  static const String _emailDomain = 'pandapurchasing.com';
  static const Duration _authTimeout = Duration(seconds: 20);
  static const Duration _dbTimeout = Duration(seconds: 15);

  AuthRepositoryImpl({
    required SupabaseService supabaseService,
    required StorageService storageService,
    required SessionService sessionService,
  }) : _supabaseService = supabaseService,
       _storageService = storageService,
       _sessionService = sessionService;

  String _generateEmail(String username) => '$username@$_emailDomain';

  @override
  Future<UserModel> login(String username, String password) async {
    try {
      final input = username.trim();
      if (kDebugMode) {
        debugPrint('[AUTH] Login input: $input');
      }

      final loginTarget = await _resolveLoginTarget(input);
      final emailCandidates = loginTarget.emailCandidates;

      AuthResponse? authResponse;
      AuthException? lastAuthException;

      for (final email in emailCandidates) {
        try {
          if (kDebugMode) {
            debugPrint('[AUTH] Trying login email: $email');
          }
          authResponse = await _supabaseService
              .signInWithPassword(email: email, password: password)
              .timeout(_authTimeout);
          lastAuthException = null;
          break;
        } on AuthException catch (e) {
          lastAuthException = e;
          if (!e.message.contains('Invalid login credentials')) rethrow;
        }
      }

      if (authResponse == null) {
        throw lastAuthException ??
            const AuthException('Invalid login credentials');
      }

      final authUser = authResponse.user;
      if (authUser == null) {
        throw Exception('Login gagal');
      }

      var userData = await _supabaseService
          .getUserById(authUser.id)
          .timeout(_dbTimeout);

      userData ??= loginTarget.userData;

      if (userData == null) {
        throw Exception('Profil pengguna belum tersedia. Hubungi owner.');
      }

      final isActive = userData['is_active'] as bool? ?? false;
      if (!isActive) {
        throw Exception('Akun Anda tidak aktif. Hubungi admin.');
      }

      await _sessionService.createSession(
        userId: authUser.id,
        accessToken: authResponse.session?.accessToken ?? '',
        refreshToken: authResponse.session?.refreshToken ?? '',
        rememberMe: true,
      );

      final user = _mapToUserModel(
        userData,
        fallbackId: authUser.id,
        fallbackUsername: input,
      );
      await _saveUserSnapshot(user);

      return user;
    } on AuthException catch (e) {
      if (e.message.contains('Invalid login credentials')) {
        throw Exception('Nomor HP/username atau password salah');
      }
      if (e.message.contains('Email not confirmed')) {
        throw Exception('Akun belum dikonfirmasi');
      }
      throw Exception('Login gagal: ${e.message}');
    } on TimeoutException {
      throw Exception('Koneksi terlalu lama. Periksa internet lalu coba lagi.');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[AUTH] Login error: ${e.runtimeType} - $e');
      }
      if (e.toString().contains('Exception:')) rethrow;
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
      final normalizedUsername = username.trim().toLowerCase();
      final normalizedPhone =
          noTelepon != null ? _normalizePhone(noTelepon) : null;
      final authEmail = _generateEmail(normalizedUsername);

      final isUsernameExists = await _supabaseService
          .isUsernameExists(normalizedUsername)
          .timeout(_dbTimeout);
      if (isUsernameExists) {
        throw Exception('Username sudah digunakan');
      }

      if (normalizedPhone != null) {
        final isPhoneExists = await _supabaseService
            .isPhoneExists(normalizedPhone)
            .timeout(_dbTimeout);
        if (isPhoneExists) {
          throw Exception('Nomor HP sudah terdaftar');
        }
      }

      final userData = await _registerPekerjaWithoutEmailRateLimit(
        username: normalizedUsername,
        namaLengkap: namaLengkap,
        email: authEmail,
        password: password,
        noTelepon: normalizedPhone,
      );

      return _mapToUserModel(userData, fallbackUsername: normalizedUsername);
    } on AuthException catch (e) {
      if (e.message.contains('already registered') ||
          e.message.contains('User already registered')) {
        throw Exception('Email atau username sudah terdaftar');
      }
      if (e.message.contains('weak_password')) {
        throw Exception('Password terlalu lemah, gunakan minimal 8 karakter');
      }
      throw Exception('Registrasi gagal: ${e.message}');
    } on TimeoutException {
      throw Exception(
        'Registrasi terlalu lama. Periksa internet lalu coba lagi.',
      );
    } catch (e) {
      final msg = e.toString().replaceAll('Exception: ', '');
      if (msg.contains('Username sudah')) rethrow;
      if (msg.contains('Nomor HP sudah')) rethrow;
      if (msg.contains('users_username_key')) {
        throw Exception('Username sudah digunakan');
      }
      if (msg.contains('users_no_telepon_unique')) {
        throw Exception('Nomor HP sudah terdaftar');
      }
      if (msg.contains('column "name"') ||
          (msg.contains('not-null constraint') && msg.contains('"name"'))) {
        throw Exception(
          'Database registrasi belum sinkron. Jalankan SQL fix registrasi terbaru di Supabase lalu coba lagi.',
        );
      }
      if (msg.contains('Email sudah')) rethrow;
      if (msg.contains('duplicate key') || msg.contains('already exists')) {
        throw Exception('Akun dengan data tersebut sudah terdaftar');
      }
      if (msg.contains('Invalid login credentials')) {
        throw Exception(
          'Akun berhasil tercatat di database, tetapi akun login Auth belum sinkron. Jalankan ulang SQL fix lalu daftar ulang dengan username/nomor berbeda.',
        );
      }
      throw Exception('Registrasi gagal: $msg');
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _supabaseService.resetPasswordForEmail(email).timeout(_authTimeout);
    } on AuthException catch (e) {
      throw Exception('Gagal mengirim email: ${e.message}');
    } on TimeoutException {
      throw Exception('Koneksi terlalu lama. Periksa internet lalu coba lagi.');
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
      await _supabaseService.updatePassword(newPassword).timeout(_authTimeout);
    } on AuthException catch (e) {
      throw Exception('Reset password gagal: ${e.message}');
    } on TimeoutException {
      throw Exception('Koneksi terlalu lama. Periksa internet lalu coba lagi.');
    } catch (e) {
      throw Exception('Reset password gagal: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> findUserByPhone(String noTelepon) async {
    try {
      final userData = await _supabaseService
          .getUserByPhone(noTelepon)
          .timeout(_dbTimeout);

      if (userData == null) {
        throw Exception('Nomor HP tidak ditemukan');
      }

      if ((userData['is_active'] as bool? ?? false) == false) {
        throw Exception('Akun tidak aktif. Hubungi owner.');
      }

      if (userData['role'] != 'pekerja') {
        throw Exception(
          'Reset password nomor HP hanya tersedia untuk pekerja.',
        );
      }

      return _mapToUserModel(userData);
    } on TimeoutException {
      throw Exception('Koneksi terlalu lama. Periksa internet lalu coba lagi.');
    } catch (e) {
      if (e.toString().contains('Exception:')) rethrow;
      throw Exception('Gagal mencari akun: ${e.toString()}');
    }
  }

  @override
  Future<void> resetPasswordByUserId({
    required String userId,
    required String newPassword,
  }) async {
    try {
      await _supabaseService
          .resetPasswordByUserId(userId: userId, newPassword: newPassword)
          .timeout(_dbTimeout);
    } on TimeoutException {
      throw Exception('Koneksi terlalu lama. Periksa internet lalu coba lagi.');
    } catch (e) {
      if (e.toString().contains('Exception:')) rethrow;
      throw Exception('Reset password gagal: ${e.toString()}');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _supabaseService.signOut();
    } catch (_) {
      // Local session still needs to be cleared.
    } finally {
      await _sessionService.clearSession();
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    try {
      if (_supabaseService.currentSession != null) return true;

      final hasLocalSession = await _sessionService.isSessionValid();
      if (!hasLocalSession) return false;

      final refreshToken = await _storageService.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) return false;

      await _supabaseService.restoreSession(refreshToken).timeout(_authTimeout);
      return _supabaseService.currentSession != null;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final userId =
          _supabaseService.currentUser?.id ?? await _storageService.getUserId();
      if (userId == null) return null;

      final userData = await _supabaseService
          .getUserById(userId)
          .timeout(_dbTimeout);
      if (userData == null) return await _getCachedUser(fallbackId: userId);

      final user = _mapToUserModel(userData, fallbackId: userId);
      await _saveUserSnapshot(user);
      return user;
    } catch (_) {
      return await _getCachedUser();
    }
  }

  @override
  Future<void> refreshToken() async {
    await _sessionService.refreshSession();
  }

  Future<_LoginTarget> _resolveLoginTarget(String input) async {
    if (_looksLikeEmail(input)) {
      throw Exception('Gunakan nomor HP atau username untuk login');
    }

    if (_looksLikePhone(input)) {
      final userData = await _supabaseService
          .getUserByPhone(input)
          .timeout(_dbTimeout);
      if (userData == null) throw Exception('Nomor HP tidak ditemukan');

      return _loginTargetFromUserData(userData);
    }

    final userData = await _supabaseService
        .getUserByUsername(input)
        .timeout(_dbTimeout);
    if (userData == null) {
      return _LoginTarget(emailCandidates: [_generateEmail(input)]);
    }

    return _loginTargetFromUserData(userData);
  }

  _LoginTarget _loginTargetFromUserData(Map<String, dynamic> userData) {
    final emails = <String>[];

    void addEmail(String? email) {
      final clean = email?.trim().toLowerCase();
      if (clean != null &&
          clean.isNotEmpty &&
          _looksLikeEmail(clean) &&
          !emails.contains(clean)) {
        emails.add(clean);
      }
    }

    final username = userData['username']?.toString();
    if (username != null && username.trim().isNotEmpty) {
      addEmail(_generateEmail(username.trim().toLowerCase()));
    }

    if (emails.isEmpty) {
      throw Exception('Akun belum memiliki data login valid');
    }

    return _LoginTarget(emailCandidates: emails, userData: userData);
  }

  Future<Map<String, dynamic>> _registerPekerjaWithoutEmailRateLimit({
    required String username,
    required String namaLengkap,
    required String email,
    required String password,
    String? noTelepon,
  }) async {
    try {
      return await _supabaseService
          .createAuthPekerjaRpc(
            username: username,
            namaLengkap: namaLengkap,
            email: email,
            password: password,
            noTelepon: noTelepon,
          )
          .timeout(_dbTimeout);
    } catch (rpcError) {
      final message = rpcError.toString();

      // P0001 from RAISE EXCEPTION may carry a human-readable duplicate
      // message (e.g. "Username sudah digunakan", "Nomor HP sudah terdaftar").
      // Extract and rethrow instead of falling through to the signup fallback.
      if (message.contains('P0001') || rpcError is PostgrestException) {
        final pgMsg =
            rpcError is PostgrestException ? (rpcError.message) : message;
        if (pgMsg.contains('Username sudah digunakan')) {
          throw Exception('Username sudah digunakan');
        }
        if (pgMsg.contains('Nomor HP sudah terdaftar')) {
          throw Exception('Nomor HP sudah terdaftar');
        }
        if (pgMsg.contains('Email sudah terdaftar')) {
          throw Exception('Email sudah terdaftar');
        }
        if (pgMsg.contains('Only owner can register')) {
          throw Exception('Hanya owner yang dapat mendaftarkan pekerja');
        }
        if (message.contains('42804') ||
            (pgMsg.contains('uuid') && pgMsg.contains('text'))) {
          throw Exception(
            'Konfigurasi database registrasi perlu diperbarui. Jalankan migration terbaru lalu coba lagi.',
          );
        }
        if (message.contains('column "name"') ||
            (pgMsg.contains('not-null constraint') &&
                pgMsg.contains('"name"'))) {
          throw Exception(
            'Database registrasi belum sinkron. Jalankan SQL fix registrasi terbaru di Supabase lalu coba lagi.',
          );
        }
      }

      final rpcMissing =
          message.contains('create_auth_pekerja') ||
          message.contains('PGRST202') ||
          message.contains('function') ||
          message.contains('schema cache') ||
          message.contains('Authentication required');

      if (!rpcMissing) rethrow;

      return _registerPekerjaWithSupabaseSignUpFallback(
        username: username,
        namaLengkap: namaLengkap,
        email: email,
        password: password,
        noTelepon: noTelepon,
      );
    }
  }

  Future<Map<String, dynamic>> _registerPekerjaWithSupabaseSignUpFallback({
    required String username,
    required String namaLengkap,
    required String email,
    required String password,
    String? noTelepon,
  }) async {
    final ownerSession = _supabaseService.currentSession;
    final ownerRefreshToken = ownerSession?.refreshToken;
    final ownerUserId = ownerSession?.user.id;

    final authResponse = await _supabaseService
        .signUp(
          email: email,
          password: password,
          data: {
            'username': username,
            'nama_lengkap': namaLengkap,
            'role': 'pekerja',
            if (noTelepon != null) 'no_telepon': noTelepon,
          },
        )
        .timeout(_authTimeout);

    final newUserId = authResponse.user?.id;
    if (newUserId == null) {
      throw Exception('Registrasi gagal');
    }

    final profileData = {
      'id': newUserId,
      'username': username,
      'password_hash': 'managed_by_supabase_auth',
      'nama_lengkap': namaLengkap,
      'role': 'pekerja',
      'is_active': true,
      'email': email,
      'no_telepon': noTelepon,
    };

    // Restore owner session BEFORE inserting user profile
    // This ensures the database insert is performed by the authenticated owner
    await _restoreOwnerSessionIfNeeded(
      ownerRefreshToken: ownerRefreshToken,
      ownerUserId: ownerUserId,
    );

    final userData = await _insertUserProfile(profileData, newUserId);

    return userData;
  }

  Future<Map<String, dynamic>> _insertUserProfile(
    Map<String, dynamic> profileData,
    String newUserId,
  ) async {
    try {
      return await _supabaseService
          .insertUserRpc(profileData)
          .timeout(_dbTimeout);
    } catch (rpcError) {
      if (rpcError is PostgrestException && rpcError.code == '23505') {
        // Trigger already created the user profile
        return profileData;
      }

      final existing = await _supabaseService
          .getUserById(newUserId)
          .timeout(_dbTimeout);
      if (existing != null) return existing;

      try {
        return await _supabaseService
            .insertUser(profileData)
            .timeout(_dbTimeout);
      } catch (e) {
        if (e is PostgrestException && e.code == '23505') {
          return profileData;
        }

        try {
          final legacyData =
              Map<String, dynamic>.from(profileData)
                ..remove('email')
                ..remove('no_telepon');

          return await _supabaseService
              .insertUser(legacyData)
              .timeout(_dbTimeout);
        } catch (legacyError) {
          if (legacyError is PostgrestException &&
              legacyError.code == '23505') {
            return profileData;
          }
          rethrow;
        }
      }
    }
  }

  bool _looksLikeEmail(String value) => value.contains('@');

  bool _looksLikePhone(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.length >= 9;
  }

  String _normalizePhone(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('62')) return '+$digits';
    if (digits.startsWith('0')) return '+62${digits.substring(1)}';
    return '+62$digits';
  }

  Future<void> _restoreOwnerSessionIfNeeded({
    required String? ownerRefreshToken,
    required String? ownerUserId,
  }) async {
    if (ownerRefreshToken == null || ownerUserId == null) return;
    if (_supabaseService.currentUser?.id == ownerUserId) return;

    await _supabaseService
        .restoreSession(ownerRefreshToken)
        .timeout(_authTimeout);
  }

  UserModel _mapToUserModel(
    Map<String, dynamic> userData, {
    String? fallbackId,
    String? fallbackUsername,
  }) {
    return UserModel(
      id: userData['id']?.toString() ?? fallbackId ?? '',
      username: userData['username']?.toString() ?? fallbackUsername ?? '',
      role: userData['role']?.toString() ?? 'pekerja',
      namaLengkap:
          userData['nama_lengkap']?.toString() ??
          userData['name']?.toString() ??
          '',
      email: userData['email']?.toString(),
      noTelepon: userData['no_telepon']?.toString(),
      isActive: userData['is_active'] as bool? ?? true,
      createdAt: _parseDateTime(userData['created_at']),
      updatedAt: _parseDateTime(userData['updated_at']),
    );
  }

  Future<void> _saveUserSnapshot(UserModel user) async {
    await _storageService.setString(StorageKeys.userRole, user.role);
    await _storageService.setString(StorageKeys.userName, user.namaLengkap);
    if (user.email != null) {
      await _storageService.setString(StorageKeys.userEmail, user.email!);
    }
    if (user.noTelepon != null) {
      await _storageService.setString(StorageKeys.userPhone, user.noTelepon!);
    }
  }

  Future<UserModel?> _getCachedUser({String? fallbackId}) async {
    final userId = fallbackId ?? await _storageService.getUserId();
    if (userId == null || userId.isEmpty) return null;

    final name = await _storageService.getString(StorageKeys.userName);
    final role = await _storageService.getString(StorageKeys.userRole);
    final email = await _storageService.getString(StorageKeys.userEmail);
    final phone = await _storageService.getString(StorageKeys.userPhone);

    return UserModel(
      id: userId,
      username: email?.split('@').first ?? phone ?? 'pekerja',
      namaLengkap: name != null && name.trim().isNotEmpty ? name : 'Pekerja',
      role: role != null && role.trim().isNotEmpty ? role : 'pekerja',
      email: email,
      noTelepon: phone,
    );
  }

  DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    try {
      if (value is String) return DateTime.parse(value);
      return DateTime.now();
    } catch (_) {
      return DateTime.now();
    }
  }
}

class _LoginTarget {
  final List<String> emailCandidates;
  final Map<String, dynamic>? userData;

  const _LoginTarget({required this.emailCandidates, this.userData});
}
