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

  /// Send password reset email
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
        params: {'p_username': username},
      );
      if (response is List && response.isNotEmpty) {
        return Map<String, dynamic>.from(response[0]);
      }
      return null;
    } catch (e) {
      rethrow;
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
}
