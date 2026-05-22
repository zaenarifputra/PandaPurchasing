import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../core/constants/route_constants.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/auth_state_model.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/panda_avatar.dart';
import '../widgets/password_strength_indicator.dart';
import '../widgets/auth_error_banner.dart';
import '../../../shared/widgets/loading_overlay.dart';
import '../../../shared/widgets/success_dialog.dart';

/// Reset Password Screen
///
/// Screen untuk reset password dengan token dari email.
/// Token didapat dari query parameter URL.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  final String token;
  final String? userId;
  final String? phone;

  const ResetPasswordScreen({
    super.key,
    required this.token,
    this.userId,
    this.phone,
  });

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleResetPassword() {
    if (_formKey.currentState!.validate()) {
      final notifier = ref.read(authProvider.notifier);
      if (widget.userId != null && widget.userId!.isNotEmpty) {
        notifier.resetPasswordByUserId(
          userId: widget.userId!,
          newPassword: _passwordController.text,
        );
      } else {
        notifier.resetPassword(
          token: widget.token,
          newPassword: _passwordController.text,
        );
      }
    }
  }

  void _showSuccessDialog() {
    showSuccessDialog(
      context: context,
      title: 'Password Berhasil Direset',
      message:
          'Password Anda telah berhasil direset. Silakan login dengan password baru.',
      onConfirm: () {
        context.go(RouteConstants.login);
      },
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text('Reset Gagal'),
            content: Text(message.replaceAll('Exception: ', '')),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  ref.read(authProvider.notifier).clearError();
                },
                child: const Text('Tutup'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    // Listen to auth state changes
    ref.listen<AuthState>(authProvider, (previous, next) {
      next.maybeWhen(
        initial: () {
          _showSuccessDialog();
        },
        error: (message) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showErrorDialog(message);
          });
        },
        orElse: () {},
      );
    });

    final isLoading = authState is AuthStateLoading;

    return LoadingOverlay(
      isLoading: isLoading,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Reset Password'),
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 40),

                  // Panda Avatar
                  const PandaAvatar(size: 80),

                  const SizedBox(height: 24),

                  // Title
                  Text('Buat Password Baru', style: AppTextStyles.heading2),

                  const SizedBox(height: 8),

                  // Subtitle
                  Text(
                    widget.phone != null && widget.phone!.isNotEmpty
                        ? 'Password baru untuk nomor ${widget.phone}'
                        : 'Password harus minimal 8 karakter',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 40),

                  // Error Banner
                  if (authState is AuthStateError)
                    AuthErrorBanner(
                      message: authState.message,
                      onDismiss: () {
                        ref.read(authProvider.notifier).clearError();
                      },
                    ),

                  // New Password
                  CustomTextField(
                    controller: _passwordController,
                    label: 'Password Baru',
                    placeholder: 'Minimal 8 karakter',
                    prefixIcon: Icons.lock,
                    isPassword: true,
                    validator: Validators.password,
                    onChanged: (value) {
                      setState(() {}); // Rebuild untuk password strength
                    },
                  ),

                  const SizedBox(height: 8),

                  // Password Strength Indicator
                  PasswordStrengthIndicator(password: _passwordController.text),

                  const SizedBox(height: 16),

                  // Confirm Password
                  CustomTextField(
                    controller: _confirmPasswordController,
                    label: 'Konfirmasi Password',
                    placeholder: 'Masukkan ulang password',
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                    validator:
                        (value) => Validators.confirmPassword(
                          value,
                          _passwordController.text,
                        ),
                  ),

                  const SizedBox(height: 32),

                  // Reset Button
                  PrimaryButton(
                    text: 'Reset Password',
                    onPressed: isLoading ? null : _handleResetPassword,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
