import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/route_constants.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/auth_state_model.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/panda_avatar.dart';
import '../../../shared/widgets/loading_overlay.dart';

/// Login Screen
///
/// Screen untuk login Owner dan Pekerja.
/// Owner: Akun sudah diberikan (pre-created)
/// Pekerja: Bisa register sendiri
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;
  bool _isLoginInProgress = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _redirectIfAlreadyLoggedIn();
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _redirectIfAlreadyLoggedIn() async {
    var user = ref.read(currentUserProvider);
    if (user == null) {
      await ref.read(authProvider.notifier).checkAuthStatus();
      user = ref.read(currentUserProvider);
    }

    if (user == null || !mounted) return;

    context.go(
      user.isOwner
          ? RouteConstants.dashboardOwner
          : RouteConstants.dashboardPekerja,
    );
  }

  void _handleLogin() {
    // Validate fields manually
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    // Check if fields are empty
    if (username.isEmpty && password.isEmpty) {
      _showValidationDialog(
        'Nomor HP/Username dan Password tidak boleh kosong',
      );
      return;
    }

    if (username.isEmpty) {
      _showValidationDialog('Nomor HP atau username tidak boleh kosong');
      return;
    }

    if (password.isEmpty) {
      _showValidationDialog('Password tidak boleh kosong');
      return;
    }

    // If validation passes, proceed with login
    setState(() => _isLoginInProgress = true);
    ref.read(authProvider.notifier).login(username, password);
  }

  void _showValidationDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder:
          (dialogContext) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.error_outline,
                      color: Colors.red[700],
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Title
                  Text(
                    'Validasi Gagal',
                    style: AppTextStyles.heading2.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  // Content
                  Text(
                    message,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.grey[600],
                      fontSize: 14,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  // Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[600],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'OK',
                        style: AppTextStyles.labelSemiBold.copyWith(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  void _showErrorDialog(String message) {
    // Extract clean error message
    String cleanMessage = message;

    // Remove technical error details
    if (message.contains('Exception:')) {
      cleanMessage = message.split('Exception:').last.trim();
    }
    if (message.contains('Login gagal:')) {
      cleanMessage = message.split('Login gagal:').last.trim();
    }

    // Simplify common error messages
    if (cleanMessage.contains('Invalid login credentials') ||
        cleanMessage.contains('Username atau password salah') ||
        cleanMessage.contains('Nomor HP/username atau password salah')) {
      cleanMessage = 'Nomor HP/username atau password salah';
    } else if (cleanMessage.contains('Username tidak ditemukan')) {
      cleanMessage = 'Username tidak ditemukan';
    } else if (cleanMessage.contains('Nomor HP tidak ditemukan')) {
      cleanMessage = 'Nomor HP tidak ditemukan';
    } else if (cleanMessage.contains('tidak aktif')) {
      cleanMessage = 'Akun Anda tidak aktif. Hubungi admin.';
    } else if (cleanMessage.contains('PostgrestException')) {
      if (cleanMessage.contains('Username tidak ditemukan')) {
        cleanMessage = 'Username tidak ditemukan';
      } else if (cleanMessage.contains('Nomor HP tidak ditemukan')) {
        cleanMessage = 'Nomor HP tidak ditemukan';
      } else {
        cleanMessage =
            'Data login belum sinkron. Jalankan SQL fix terbaru lalu coba login lagi.';
      }
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder:
          (dialogContext) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.error_outline,
                      color: Colors.red[700],
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Title
                  Text(
                    'Login Gagal',
                    style: AppTextStyles.heading2.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  // Content
                  Text(
                    cleanMessage,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.grey[600],
                      fontSize: 14,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  // Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        // Clear error after closing dialog
                        ref.read(authProvider.notifier).clearError();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[600],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'OK',
                        style: AppTextStyles.labelSemiBold.copyWith(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen to auth state changes
    ref.listen<AuthState>(authProvider, (previous, next) {
      next.maybeWhen(
        authenticated: (user) {
          setState(() => _isLoginInProgress = false);
          // Navigate to dashboard based on role
          if (user.isOwner) {
            context.go(RouteConstants.dashboardOwner);
          } else {
            context.go(RouteConstants.dashboardPekerja);
          }
        },
        error: (message) {
          setState(() => _isLoginInProgress = false);
          // Show error dialog instead of banner
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showErrorDialog(message);
          });
        },
        unauthenticated: () {
          setState(() => _isLoginInProgress = false);
        },
        orElse: () {},
      );
    });

    return LoadingOverlay(
      isLoading: _isLoginInProgress,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 40),

                        // Panda Avatar
                        const Center(child: PandaAvatar(size: 100)),

                        const SizedBox(height: 24),

                        // Welcome Text
                        Text(
                          'Selamat Datang!',
                          style: AppTextStyles.heading1.copyWith(fontSize: 26),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 8),

                        // App Name
                        Text(
                          'Panda Purchasing',
                          style: AppTextStyles.heading2.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 32),

                        // Username Field
                        CustomTextField(
                          controller: _usernameController,
                          label: 'Nomor HP / Username',
                          placeholder: 'Masukkan nomor HP atau username',
                          prefixIcon: Icons.phone_android,
                        ),

                        const SizedBox(height: 20),

                        // Password Field
                        CustomTextField(
                          controller: _passwordController,
                          label: 'Password',
                          placeholder: 'Masukkan password',
                          prefixIcon: Icons.lock,
                          isPassword: true,
                        ),

                        const SizedBox(height: 8),

                        // Remember Me & Forgot Password
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Remember Me Checkbox
                            Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: Checkbox(
                                      value: _rememberMe,
                                      onChanged: (value) {
                                        setState(() {
                                          _rememberMe = value ?? false;
                                        });
                                      },
                                      activeColor: AppColors.primary,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      'Ingat Saya',
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Forgot Password Link
                            TextButton(
                              onPressed:
                                  () => context.push(
                                    RouteConstants.forgotPassword,
                                  ),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'Lupa kata sandi?',
                                style: AppTextStyles.labelSemiBold.copyWith(
                                  color: AppColors.primary,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Login Button
                        PrimaryButton(
                          text: 'Masuk',
                          onPressed: _isLoginInProgress ? null : _handleLogin,
                        ),

                        const SizedBox(height: 24),

                        // Divider
                        Row(
                          children: [
                            const Expanded(child: Divider()),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Text(
                                'atau',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textTertiary,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const Expanded(child: Divider()),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Register Link (untuk pekerja)
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Belum punya akun? ',
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontSize: 13,
                              ),
                            ),
                            TextButton(
                              onPressed:
                                  () => context.push(RouteConstants.register),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 0,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'Daftar Sekarang',
                                style: AppTextStyles.labelSemiBold.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const Spacer(),

                        // Help Footer
                        Padding(
                          padding: const EdgeInsets.only(bottom: 24, top: 16),
                          child: Text(
                            'Butuh bantuan? Hubungi Admin',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textTertiary,
                              fontSize: 11,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
