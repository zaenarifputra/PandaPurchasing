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
import '../widgets/password_strength_indicator.dart';
import '../widgets/auth_error_banner.dart';
import '../../../shared/widgets/loading_overlay.dart';

/// Register Screen
///
/// Screen untuk registrasi pekerja baru (self-registration).
/// Owner tidak bisa register, akun owner sudah diberikan.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _namaLengkapController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _noTeleponController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _namaLengkapController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _noTeleponController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister() {
    if (_formKey.currentState!.validate()) {
      ref
          .read(authProvider.notifier)
          .registerPekerja(
            namaLengkap: _namaLengkapController.text.trim(),
            username: _usernameController.text.trim(),
            password: _passwordController.text,
            email:
                _emailController.text.trim().isEmpty
                    ? null
                    : _emailController.text.trim(),
            noTelepon:
                _noTeleponController.text.trim().isEmpty
                    ? null
                    : _noTeleponController.text.trim(),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    // Listen to auth state changes
    ref.listen<AuthState>(authProvider, (previous, next) {
      next.maybeWhen(
        authenticated: (user) {
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Registrasi berhasil! Selamat datang.'),
              backgroundColor: Colors.green,
            ),
          );
          // Navigate to pekerja dashboard (pekerja only can register)
          context.go('/dashboard/pekerja');
        },
        error: (message) {
          // Error banner will show automatically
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
          title: const Text('Daftar Akun Pekerja'),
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
                  // Panda Avatar
                  const PandaAvatar(size: 80),

                  const SizedBox(height: 16),

                  // Title
                  Text('Daftar Sebagai Pekerja', style: AppTextStyles.heading2),

                  const SizedBox(height: 8),

                  // Subtitle
                  Text(
                    'Isi data diri Anda dengan lengkap',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Error Banner
                  if (authState is AuthStateError)
                    AuthErrorBanner(
                      message: authState.message,
                      onDismiss: () {
                        ref.read(authProvider.notifier).clearError();
                      },
                    ),

                  // Nama Lengkap
                  CustomTextField(
                    controller: _namaLengkapController,
                    label: 'Nama Lengkap',
                    placeholder: 'Masukkan nama lengkap',
                    prefixIcon: Icons.person,
                    validator:
                        (value) => Validators.required(value, 'Nama lengkap'),
                  ),

                  const SizedBox(height: 16),

                  // Username
                  CustomTextField(
                    controller: _usernameController,
                    label: 'Username',
                    placeholder: 'Masukkan username',
                    prefixIcon: Icons.account_circle,
                    validator: Validators.username,
                  ),

                  const SizedBox(height: 16),

                  // Email (Optional)
                  CustomTextField(
                    controller: _emailController,
                    label: 'Email (Opsional)',
                    placeholder: 'Masukkan email',
                    prefixIcon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value != null && value.isNotEmpty) {
                        return Validators.email(value);
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // No. Telepon (Optional)
                  CustomTextField(
                    controller: _noTeleponController,
                    label: 'No. Telepon (Opsional)',
                    placeholder: 'Masukkan no. telepon',
                    prefixIcon: Icons.phone,
                    keyboardType: TextInputType.phone,
                    validator: Validators.phoneNumber,
                  ),

                  const SizedBox(height: 16),

                  // Password
                  CustomTextField(
                    controller: _passwordController,
                    label: 'Password',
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

                  // Konfirmasi Password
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

                  // Register Button
                  PrimaryButton(
                    text: 'Daftar',
                    onPressed: isLoading ? null : _handleRegister,
                  ),

                  const SizedBox(height: 24),

                  // Login Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Sudah punya akun? ',
                        style: AppTextStyles.bodyMedium,
                      ),
                      TextButton(
                        onPressed: () => context.pop(),
                        child: Text(
                          'Masuk',
                          style: AppTextStyles.labelSemiBold.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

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
                            'Akun Anda akan diverifikasi oleh admin sebelum dapat digunakan',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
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
