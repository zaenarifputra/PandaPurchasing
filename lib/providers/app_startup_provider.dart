import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';

/// App Startup Provider
///
/// Provider ini dijalankan saat app pertama kali dibuka.
/// Fungsinya:
/// 1. Delay untuk splash screen (2 detik)
/// 2. Check auth status (apakah user sudah login)
/// 3. Return route path untuk redirect
///
/// Digunakan di SplashScreen untuk menunggu startup selesai.
final appStartupProvider = FutureProvider<String>((ref) async {
  // Delay untuk splash screen (minimal 2 detik) - jalankan bersamaan dengan check auth
  await Future.wait([
    Future.delayed(const Duration(seconds: 2)),
    ref.read(authProvider.notifier).checkAuthStatus(),
  ]);

  // Get auth state untuk determine redirect
  final authState = ref.read(authProvider);

  return authState.when(
    authenticated: (user) {
      // Redirect ke dashboard sesuai role
      return user.isOwner ? '/dashboard/owner' : '/dashboard/pekerja';
    },
    unauthenticated: () => '/login',
    initial: () => '/login',
    loading: () => '/login',
    error: (_) => '/login',
  );
});
