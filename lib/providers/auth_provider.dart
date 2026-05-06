import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/auth_state_model.dart';
import '../models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/auth_repository_mock.dart';
// import '../data/repositories/auth_repository_impl.dart';
// import '../data/services/supabase_service.dart';
// import '../data/services/storage_service.dart';
// import '../data/services/session_service.dart';

// ==================== MOCK MODE (Frontend Only) ====================
// Uncomment ini untuk mode frontend-only tanpa backend
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryMock();
});

// ==================== PRODUCTION MODE (With Backend) ====================
// Uncomment ini dan comment yang di atas untuk production dengan Supabase
// final supabaseServiceProvider = Provider<SupabaseService>((ref) {
//   return SupabaseService();
// });

// final storageServiceProvider = Provider<StorageService>((ref) {
//   return StorageService();
// });

// final sessionServiceProvider = Provider<SessionService>((ref) {
//   return SessionService(storageService: ref.watch(storageServiceProvider));
// });

// final authRepositoryProvider = Provider<AuthRepository>((ref) {
//   return AuthRepositoryImpl(
//     supabaseService: ref.watch(supabaseServiceProvider),
//     storageService: ref.watch(storageServiceProvider),
//     sessionService: ref.watch(sessionServiceProvider),
//   );
// });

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

  /// Kirim email reset password
  Future<void> sendPasswordResetEmail(String email) async {
    state = const AuthState.loading();

    try {
      await _authRepository.sendPasswordResetEmail(email);

      // Kembali ke initial state setelah berhasil kirim email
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

  /// Logout
  Future<void> logout() async {
    try {
      await _authRepository.logout();
      state = const AuthState.unauthenticated();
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
