import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';
import 'service_providers.dart';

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
  final currentUser = ref.read(currentUserProvider);
  if (currentUser != null) {
    return currentUser.isOwner ? '/dashboard/owner' : '/dashboard/pekerja';
  }

  // Delay pendek supaya splash tetap halus, tapi startup tidak menggantung
  // saat restore session/profile Supabase lambat.
  await Future.wait([
    Future.delayed(const Duration(milliseconds: 600)),
    ref
        .read(authProvider.notifier)
        .checkAuthStatus()
        .timeout(const Duration(seconds: 5), onTimeout: () {}),
  ]);

  // Get auth state untuk determine redirect
  final authState = ref.read(authProvider);

  return await authState.when<Future<String>>(
    authenticated: (user) async {
      // Redirect ke dashboard sesuai role
      return user.isOwner ? '/dashboard/owner' : '/dashboard/pekerja';
    },
    unauthenticated: () => _routeFromLocalSession(ref),
    initial: () => _routeFromLocalSession(ref),
    loading: () => _routeFromLocalSession(ref),
    error: (_) async => '/login',
  );
});

Future<String> _routeFromLocalSession(Ref ref) async {
  final hasLocalSession = await ref
      .read(sessionServiceProvider)
      .isSessionValid()
      .timeout(const Duration(milliseconds: 800), onTimeout: () => false);

  return hasLocalSession ? '/dashboard/pekerja' : '/login';
}
