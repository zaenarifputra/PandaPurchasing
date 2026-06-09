import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/auth_state_model.dart';
import '../models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/auth_repository_simple.dart';
import '../data/services/notification_service.dart';
import 'service_providers.dart';

// ==================== MODE SELECTION ====================
// Set ke true untuk menggunakan mode sederhana (tanpa Supabase Auth)
// Set ke false untuk menggunakan mode production (dengan Supabase Auth)
const bool useSimpleMode = false;

// ==================== AUTH REPOSITORY PROVIDER ====================
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (useSimpleMode) {
    // Simple Mode: Login langsung dari tabel users tanpa Supabase Auth
    return AuthRepositorySimple(
      supabaseService: ref.watch(supabaseServiceProvider),
      storageService: ref.watch(storageServiceProvider),
      sessionService: ref.watch(sessionServiceProvider),
    );
  } else {
    // Production Mode: Login dengan Supabase Auth
    return AuthRepositoryImpl(
      supabaseService: ref.watch(supabaseServiceProvider),
      storageService: ref.watch(storageServiceProvider),
      sessionService: ref.watch(sessionServiceProvider),
    );
  }
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;

  AuthNotifier(this._authRepository) : super(const AuthState.initial());

  /// Login dengan username dan password
  Future<void> login(String username, String password) async {
    // Set loading state
    state = const AuthState.loading();

    try {
      // Call repository untuk login
      final user = await _authRepository.login(username, password);

      // Set authenticated state dengan user data
      state = AuthState.authenticated(user);

      // Start listening to notifications based on role
      NotificationService().listenToTransaksi(user.role);
    } catch (e) {
      // Set error state jika gagal
      state = AuthState.error(e.toString());
    }
  }

  /// Register pekerja baru (self-registration)
  Future<void> registerPekerja({
    required String namaLengkap,
    required String username,
    required String password,
    String? email,
    String? noTelepon,
  }) async {
    state = const AuthState.loading();

    try {
      final user = await _authRepository.registerPekerja(
        namaLengkap: namaLengkap,
        username: username,
        password: password,
        email: email,
        noTelepon: noTelepon,
      );

      state = AuthState.authenticated(user);
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  /// Kirim reset link email jika flow email diaktifkan.
  Future<void> sendPasswordResetEmail(String email) async {
    state = const AuthState.loading();

    try {
      await _authRepository.sendPasswordResetEmail(email);

      // Kembali ke initial state setelah berhasil mengirim request.
      state = const AuthState.initial();
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  /// Reset password dengan token
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    state = const AuthState.loading();

    try {
      await _authRepository.resetPassword(
        token: token,
        newPassword: newPassword,
      );

      // Kembali ke initial state setelah berhasil reset
      state = const AuthState.initial();
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  Future<void> resetPasswordByUserId({
    required String userId,
    required String newPassword,
  }) async {
    state = const AuthState.loading();

    try {
      await _authRepository.resetPasswordByUserId(
        userId: userId,
        newPassword: newPassword,
      );

      state = const AuthState.initial();
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  /// Logout
  Future<void> logout() async {
    try {
      await _authRepository.logout();
      state = const AuthState.unauthenticated();

      // Stop listening to notifications
      NotificationService().stopListening();
    } catch (e) {
      // Tetap set unauthenticated meskipun error
      state = const AuthState.unauthenticated();
    }
  }

  /// Check auth status (untuk app startup)
  Future<void> checkAuthStatus() async {
    state = const AuthState.loading();

    try {
      final isLoggedIn = await _authRepository.isLoggedIn();

      if (isLoggedIn) {
        final user = await _authRepository.getCurrentUser();

        if (user != null) {
          state = AuthState.authenticated(user);
          NotificationService().listenToTransaksi(user.role);
        } else {
          state = const AuthState.unauthenticated();
        }
      } else {
        state = const AuthState.unauthenticated();
      }
    } catch (e) {
      // Jika error, anggap unauthenticated
      state = const AuthState.unauthenticated();
    }
  }

  /// Clear error state
  void clearError() {
    if (state is AuthStateError) {
      state = const AuthState.initial();
    }
  }

  /// Refresh current user profile from Supabase/public.users.
  Future<void> refreshCurrentUser() async {
    final user = await _authRepository.getCurrentUser();
    if (user != null) {
      state = AuthState.authenticated(user);
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});

/// Helper provider untuk get current user
final currentUserProvider = Provider<UserModel?>((ref) {
  final authState = ref.watch(authProvider);

  return authState.maybeWhen(authenticated: (user) => user, orElse: () => null);
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);

  return authState.maybeWhen(authenticated: (_) => true, orElse: () => false);
});
