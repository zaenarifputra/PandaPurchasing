import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase Service
///
/// Service untuk handle komunikasi dengan Supabase.
/// Menyediakan methods untuk auth, database, dan storage operations.
class SupabaseService {
  // Singleton pattern
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  /// Get Supabase client instance
  SupabaseClient get client => Supabase.instance.client;

  /// Get current auth user
  User? get currentUser => client.auth.currentUser;

  /// Get current session
  Session? get currentSession => client.auth.currentSession;

  // ==================== AUTH METHODS ====================

  /// Login dengan username dan password
  ///
  /// Catatan: Supabase default menggunakan email untuk auth.
  /// Kita akan query user berdasarkan username, lalu gunakan email untuk login.
  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Register user baru
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await client.auth.signUp(
        email: email,
        password: password,
        data: data,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Logout
  Future<void> signOut() async {
    try {
      await client.auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  /// Send password reset email when email reset flow is enabled.
  Future<void> resetPasswordForEmail(String email) async {
    try {
      await client.auth.resetPasswordForEmail(email);
    } catch (e) {
      rethrow;
    }
  }

  /// Update password
  Future<UserResponse> updatePassword(String newPassword) async {
    try {
      final response = await client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Verify OTP for password reset
  Future<AuthResponse> verifyOTP({
    required String email,
    required String token,
    required OtpType type,
  }) async {
    try {
      final response = await client.auth.verifyOTP(
        email: email,
        token: token,
        type: type,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // ==================== DATABASE METHODS ====================

  /// Get user by username (uses RPC to bypass RLS during login)
  Future<Map<String, dynamic>?> getUserByUsername(String username) async {
    try {
      final response = await client.rpc(
        'get_user_by_username',
        params: {'p_username': username.trim().toLowerCase()},
      );
      if (response is Map<String, dynamic>) {
        return response;
      }
      if (response is List && response.isNotEmpty) {
        return Map<String, dynamic>.from(response[0]);
      }
      return null;
    } catch (e) {
      // Fallback for databases that have not installed the RPC yet.
      try {
        return await client
            .from('users')
            .select()
            .eq('username', username.trim().toLowerCase())
            .maybeSingle();
      } catch (_) {
        rethrow;
      }
    }
  }

  /// Get user by ID
  Future<Map<String, dynamic>?> getUserById(String userId) async {
    try {
      final response =
          await client.from('users').select().eq('id', userId).maybeSingle();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Insert new user to database
  Future<Map<String, dynamic>> insertUser(Map<String, dynamic> userData) async {
    try {
      final response =
          await client.from('users').insert(userData).select().single();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Insert new user via RPC (bypasses RLS with SECURITY DEFINER)
  Future<Map<String, dynamic>> insertUserRpc(
    Map<String, dynamic> userData,
  ) async {
    try {
      final response = await client.rpc(
        'create_pekerja',
        params: {
          'p_id': userData['id'],
          'p_username': userData['username'],
          'p_nama_lengkap': userData['nama_lengkap'],
          'p_password_hash':
              userData['password_hash'] ?? 'managed_by_supabase_auth',
          'p_role': userData['role'] ?? 'pekerja',
          'p_is_active': userData['is_active'] ?? true,
          'p_email': userData['email'],
          'p_no_telepon': userData['no_telepon'],
        },
      );
      if (response is Map<String, dynamic>) {
        return response;
      }
      // Fallback: fetch the user we just created
      return await getUserById(userData['id']) ?? userData;
    } catch (e) {
      // If RPC doesn't exist, fallback to direct insert
      try {
        return await insertUser(userData);
      } catch (_) {
        rethrow;
      }
    }
  }

  /// Create a worker in auth.users and public.users without sending email.
  ///
  /// Requires the `create_auth_pekerja` SECURITY DEFINER RPC from migration 007.
  Future<Map<String, dynamic>> createAuthPekerjaRpc({
    required String username,
    required String namaLengkap,
    required String email,
    required String password,
    String? noTelepon,
  }) async {
    try {
      final response = await client.rpc(
        'create_auth_pekerja',
        params: {
          'p_username': username,
          'p_nama_lengkap': namaLengkap,
          'p_email': email,
          'p_password': password,
          'p_no_telepon': noTelepon,
        },
      );

      if (response is Map<String, dynamic>) {
        return response;
      }
      if (response is List && response.isNotEmpty) {
        return Map<String, dynamic>.from(response.first);
      }

      throw Exception('RPC create_auth_pekerja tidak mengembalikan data');
    } catch (e) {
      rethrow;
    }
  }

  /// Set/restore a session from refresh token
  Future<void> restoreSession(String refreshToken) async {
    try {
      await client.auth.setSession(refreshToken);
    } catch (e) {
      rethrow;
    }
  }

  /// Update user data
  Future<Map<String, dynamic>> updateUser(
    String userId,
    Map<String, dynamic> userData,
  ) async {
    try {
      final response =
          await client
              .from('users')
              .update(userData)
              .eq('id', userId)
              .select()
              .single();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Check if username exists
  Future<bool> isUsernameExists(String username) async {
    try {
      final response =
          await client
              .from('users')
              .select('id')
              .eq('username', username)
              .maybeSingle();
      return response != null;
    } catch (e) {
      rethrow;
    }
  }

  /// Check if phone number exists in user profiles.
  Future<bool> isPhoneExists(String noTelepon) async {
    try {
      final normalized = _normalizePhone(noTelepon);
      final response =
          await client
              .from('users')
              .select('id')
              .or('no_telepon.eq.$normalized,no_telepon.eq.$noTelepon')
              .maybeSingle();
      return response != null;
    } catch (e) {
      rethrow;
    }
  }

  /// Get user profile by phone number.
  Future<Map<String, dynamic>?> getUserByPhone(String noTelepon) async {
    try {
      final normalized = _normalizePhone(noTelepon);
      try {
        final rpcResponse = await client.rpc(
          'get_user_by_phone_for_reset',
          params: {'p_no_telepon': normalized},
        );
        if (rpcResponse is Map<String, dynamic>) return rpcResponse;
        if (rpcResponse is List && rpcResponse.isNotEmpty) {
          return Map<String, dynamic>.from(rpcResponse.first);
        }
      } catch (_) {
        // Fallback for databases that have not installed the RPC yet.
      }

      final response =
          await client
              .from('users')
              .select()
              .or('no_telepon.eq.$normalized,no_telepon.eq.$noTelepon')
              .maybeSingle();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Reset password directly through an RPC.
  Future<void> resetPasswordByUserId({
    required String userId,
    required String newPassword,
  }) async {
    try {
      await client.rpc(
        'reset_user_password_direct',
        params: {'p_user_id': userId, 'p_new_password': newPassword},
      );
    } catch (e) {
      rethrow;
    }
  }

  String _normalizePhone(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('62')) return '+$digits';
    if (digits.startsWith('0')) return '+62${digits.substring(1)}';
    return '+62$digits';
  }
}
