import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/route_constants.dart';
import '../providers/auth_provider.dart';
import '../features/auth/screens/splash_screen_v2.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/reset_password_screen.dart';
import '../features/pekerja/screens/pekerja_shell_screen.dart';
import '../features/pekerja/screens/payment_method_screen.dart';
import '../features/pekerja/screens/transaction_success_screen.dart';
import '../features/owner/transaction/screens/transaction_screen.dart';
import '../features/owner/restock/screens/restock_screen.dart';
import '../features/owner/product/screens/product_screen.dart';
import '../features/owner/screens/owner_dashboard_screen.dart';
import '../features/owner/profile/screens/pengaturan_screen.dart';
import '../features/owner/profile/screens/lupa_password_screen.dart';
import '../features/owner/profile/screens/ubah_password_screen.dart';
import '../features/owner/notifications/screens/notification_screen.dart';
import '../features/owner/stok_rusak/screens/stok_rusak_screen.dart';

/// Router Provider
///
/// Provider untuk GoRouter configuration.
/// Mengelola routing dan navigation di seluruh aplikasi.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RouteConstants.splash,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final path = state.uri.path;
      final authState = ref.read(authProvider);

      final isAuthRoute = {
        RouteConstants.splash,
        RouteConstants.login,
        RouteConstants.register,
        RouteConstants.forgotPassword,
        RouteConstants.resetPassword,
      }.contains(path);

      final isOwnerRoute = path.startsWith('/dashboard/owner');
      final isPekerjaRoute = path.startsWith('/dashboard/pekerja');
      final isRegisterRoute = path == RouteConstants.register;

      return authState.maybeWhen(
        authenticated: (user) {
          final home =
              user.isOwner
                  ? RouteConstants.dashboardOwner
                  : RouteConstants.dashboardPekerja;

          if (path == RouteConstants.splash || path == RouteConstants.login) {
            return home;
          }

          if (isRegisterRoute && !user.isOwner) {
            return home;
          }

          if (isOwnerRoute && !user.isOwner) {
            return RouteConstants.dashboardPekerja;
          }

          if (isPekerjaRoute && user.isOwner) {
            return RouteConstants.dashboardOwner;
          }

          return null;
        },
        unauthenticated: () {
          if (isAuthRoute) return null;
          return RouteConstants.login;
        },
        error: (_) {
          if (isAuthRoute) return null;
          return RouteConstants.login;
        },
        orElse: () {
          if (isAuthRoute) return null;
          return RouteConstants.splash;
        },
      );
    },

    // Route definitions
    routes: [
      // Splash Screen
      GoRoute(
        path: RouteConstants.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreenV2(),
      ),

      // Login Screen
      GoRoute(
        path: RouteConstants.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),

      // Register Screen (Pekerja)
      GoRoute(
        path: RouteConstants.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // Forgot Password Screen
      GoRoute(
        path: RouteConstants.forgotPassword,
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // Reset Password Screen
      GoRoute(
        path: RouteConstants.resetPassword,
        name: 'reset-password',
        builder: (context, state) {
          final token = state.uri.queryParameters['token'] ?? '';
          final userId = state.uri.queryParameters['userId'];
          final phone = state.uri.queryParameters['phone'];
          return ResetPasswordScreen(
            token: token,
            userId: userId,
            phone: phone,
          );
        },
      ),

      // ===== DASHBOARD ROUTES =====

      // Owner Dashboard
      GoRoute(
        path: RouteConstants.dashboardOwner,
        name: 'dashboard-owner',
        pageBuilder:
            (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const OwnerDashboardScreen(),
              transitionDuration: const Duration(milliseconds: 250),
              transitionsBuilder: (
                context,
                animation,
                secondaryAnimation,
                child,
              ) {
                // Smooth horizontal slide transition
                const begin = Offset(0.0, 0.0);
                const end = Offset.zero;
                const curve = Curves.easeInOut;

                var tween = Tween(
                  begin: begin,
                  end: end,
                ).chain(CurveTween(curve: curve));

                return SlideTransition(
                  position: animation.drive(tween),
                  child: child,
                );
              },
            ),
      ),

      // Owner Transaction
      GoRoute(
        path: RouteConstants.transaction,
        name: 'transaction',
        pageBuilder:
            (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const TransactionScreen(),
              transitionDuration: const Duration(milliseconds: 250),
              transitionsBuilder: (
                context,
                animation,
                secondaryAnimation,
                child,
              ) {
                // Smooth horizontal slide transition
                const begin = Offset(0.0, 0.0);
                const end = Offset.zero;
                const curve = Curves.easeInOut;

                var tween = Tween(
                  begin: begin,
                  end: end,
                ).chain(CurveTween(curve: curve));

                return SlideTransition(
                  position: animation.drive(tween),
                  child: child,
                );
              },
            ),
      ),

      // Owner Restock
      GoRoute(
        path: RouteConstants.restock,
        name: 'restock',
        pageBuilder:
            (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const RestockScreen(),
              transitionDuration: const Duration(milliseconds: 250),
              transitionsBuilder: (
                context,
                animation,
                secondaryAnimation,
                child,
              ) {
                const begin = Offset(0.0, 0.0);
                const end = Offset.zero;
                const curve = Curves.easeInOut;
                var tween = Tween(
                  begin: begin,
                  end: end,
                ).chain(CurveTween(curve: curve));
                return SlideTransition(
                  position: animation.drive(tween),
                  child: child,
                );
              },
            ),
      ),

      // Stok Rusak
      GoRoute(
        path: RouteConstants.stokRusak,
        name: 'stok-rusak',
        pageBuilder:
            (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const StokRusakScreen(),
              transitionDuration: const Duration(milliseconds: 250),
              transitionsBuilder: (
                context,
                animation,
                secondaryAnimation,
                child,
              ) {
                const begin = Offset(0.0, 0.0);
                const end = Offset.zero;
                const curve = Curves.easeInOut;
                var tween = Tween(
                  begin: begin,
                  end: end,
                ).chain(CurveTween(curve: curve));
                return SlideTransition(
                  position: animation.drive(tween),
                  child: child,
                );
              },
            ),
      ),

      // Owner Product Management
      GoRoute(
        path: RouteConstants.manajemenProduk,
        name: 'manajemen-produk',
        pageBuilder:
            (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const ProductScreen(),
              transitionDuration: const Duration(milliseconds: 250),
              transitionsBuilder: (
                context,
                animation,
                secondaryAnimation,
                child,
              ) {
                const begin = Offset(0.0, 0.0);
                const end = Offset.zero;
                const curve = Curves.easeInOut;
                var tween = Tween(
                  begin: begin,
                  end: end,
                ).chain(CurveTween(curve: curve));
                return SlideTransition(
                  position: animation.drive(tween),
                  child: child,
                );
              },
            ),
      ),
      // Pengaturan Profile
      GoRoute(
        path: RouteConstants.pengaturan,
        name: 'pengaturan',
        builder: (context, state) => const PengaturanScreen(),
      ),

      // Lupa Password Owner
      GoRoute(
        path: RouteConstants.lupaPasswordOwner,
        name: 'lupa-password-owner',
        builder: (context, state) => const LupaPasswordScreen(),
      ),

      // Ubah Password Owner
      GoRoute(
        path: RouteConstants.ubahPasswordOwner,
        name: 'ubah-password-owner',
        builder: (context, state) => const UbahPasswordScreen(),
      ),

      // Notifikasi
      GoRoute(
        path: RouteConstants.notifikasi,
        name: 'notifikasi',
        builder: (context, state) => const NotificationScreen(),
      ),

      // Pekerja Shell (wraps Dashboard, Kasir, Riwayat, Produk tabs)
      GoRoute(
        path: RouteConstants.dashboardPekerja,
        name: 'dashboard-pekerja',
        builder: (context, state) => const PekerjaShellScreen(),
      ),

      // Payment Method
      GoRoute(
        path: RouteConstants.paymentMethod,
        name: 'payment-method',
        builder: (context, state) => const PaymentMethodScreen(),
      ),

      // Transaction Success
      GoRoute(
        path: RouteConstants.transactionSuccess,
        name: 'transaction-success',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return TransactionSuccessScreen(
            totalAmount: extra?['totalAmount'] ?? 0,
            paymentMethod: extra?['paymentMethod'] ?? 'Tunai',
          );
        },
      ),
    ],

    // Error page
    errorBuilder:
        (context, state) => Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Page Not Found',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(state.error.toString()),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => context.go(RouteConstants.login),
                  child: const Text('Back to Login'),
                ),
              ],
            ),
          ),
        ),
  );
});
