import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_dimensions.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/primary_button.dart';

/// Login screen matching Figma design
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    // TODO: Implement login logic
    final username = _usernameController.text;
    final password = _passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mohon isi semua field'),
          backgroundColor: AppColors.primary,
        ),
      );
      return;
    }

    // Navigate to dashboard based on role
    // This will be implemented with actual authentication
  }

  void _handleForgotPassword() {
    // TODO: Navigate to forgot password screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fitur lupa kata sandi akan segera hadir')),
    );
  }

  void _handleCreateAccount() {
    // TODO: Navigate to registration screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fitur registrasi akan segera hadir')),
    );
  }

  void _handleContactAdmin() {
    // TODO: Navigate to contact admin screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fitur hubungi admin akan segera hadir')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom,
            ),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacing20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header Section with Mascot and Title
                    _buildHeader(),

                    // Login Form
                    _buildLoginForm(),

                    // Spacer to push footer to bottom
                    const Spacer(),

                    // Footer
                    _buildFooter(),

                    const SizedBox(height: AppDimensions.spacing24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppDimensions.spacing32,
        bottom: AppDimensions.spacing32,
      ),
      child: Column(
        children: [
          // Panda Mascot Avatar
          Container(
            width: AppDimensions.avatarSize,
            height: AppDimensions.avatarSize,
            decoration: BoxDecoration(
              color: AppColors.avatarBackground,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white,
                width: AppDimensions.avatarBorderWidth,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0D000000),
                  blurRadius: 2,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/panda_mascot.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.person,
                      size: 60,
                      color: AppColors.textTertiary,
                    );
                  },
                ),
              ),
            ),
          ),

          const SizedBox(height: AppDimensions.spacing16),

          // Welcome Text
          Text(
            'Selamat Datang!',
            style: AppTextStyles.heading1,
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: AppDimensions.spacing4),

          // App Name
          Text(
            'Panda Purchasing',
            style: AppTextStyles.heading2,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spacing40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Username Field
          CustomTextField(
            controller: _usernameController,
            label: 'Nama Pengguna',
            placeholder: 'Masukkan nama pengguna',
            prefixIconPath: 'assets/icons/user_icon.png',
          ),

          const SizedBox(height: AppDimensions.spacing16),

          // Password Field
          CustomTextField(
            controller: _passwordController,
            label: 'Kata Sandi',
            placeholder: 'Masukkan kata sandi',
            prefixIconPath: 'assets/icons/lock_icon.png',
            obscureText: _obscurePassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                color: AppColors.textTertiary,
                size: 20,
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
          ),

          const SizedBox(height: AppDimensions.spacing4),

          // Forgot Password Link
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _handleForgotPassword,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacing4,
                  vertical: AppDimensions.spacing4,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Lupa kata sandi?',
                style: AppTextStyles.labelRegular,
              ),
            ),
          ),

          const SizedBox(height: AppDimensions.spacing40),

          // Login Button
          PrimaryButton(text: 'Masuk', onPressed: _handleLogin),

          const SizedBox(height: AppDimensions.spacing24),

          // Create Account Link
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Belum Punya akun? ', style: AppTextStyles.bodyLarge),
              TextButton(
                onPressed: _handleCreateAccount,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text('Buat Akun', style: AppTextStyles.linkPrimary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppDimensions.spacing16,
        bottom: AppDimensions.spacing16,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Butuh bantuan? ', style: AppTextStyles.bodyLarge),
          TextButton(
            onPressed: _handleContactAdmin,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text('Hubungi Admin', style: AppTextStyles.linkPrimary),
          ),
        ],
      ),
    );
  }
}
