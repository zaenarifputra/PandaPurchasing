import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/auth_state_model.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/panda_avatar.dart';
import '../widgets/auth_error_banner.dart';
import '../../../shared/widgets/loading_overlay.dart';
import '../../../shared/widgets/success_dialog.dart';

/// Forgot Password Screen
///
/// Screen untuk reset password via email.
/// User input email, sistem kirim link reset ke email.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _handleSendResetLink() {
    if (_formKey.currentState!.validate()) {
      ref
          .read(authProvider.notifier)
          .sendPasswordResetEmail(_emailController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    // Listen to auth state changes
    ref.listen<AuthState>(authProvider, (previous, next) {
      next.maybeWhen(
        initial: () {
          // Show success dialog
          showSuccessDialog(
            context: context,
            title: 'Email Terkirim',
            message:
                'Link reset password telah dikirim ke email Anda. Silakan cek inbox atau spam folder.',
            onConfirm: () {
              context.pop(); // Close dialog
              context.pop(); // Back to login
            },
          );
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
          title: const Text('Lupa Kata Sandi'),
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
                  Text('Lupa Kata Sandi?', style: AppTextStyles.heading2),

                  const SizedBox(height: 8),

                  // Subtitle
                  Text(
                    'Masukkan email Anda untuk reset password',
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

                  // Email Field
                  CustomTextField(
                    controller: _emailController,
                    label: 'Email',
                    placeholder: 'Masukkan email Anda',
                    prefixIcon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                  ),

                  const SizedBox(height: 24),

                  // Info Box
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Link reset password akan dikirim ke email Anda',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Send Button
                  PrimaryButton(
                    text: 'Kirim Link Reset',
                    onPressed: isLoading ? null : _handleSendResetLink,
                  ),

                  const SizedBox(height: 24),

                  // Back to Login
                  TextButton(
                    onPressed: () => context.pop(),
                    child: Text(
                      'Kembali ke Login',
                      style: AppTextStyles.labelSemiBold.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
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
