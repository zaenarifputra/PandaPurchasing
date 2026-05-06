import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_dimensions.dart';
import '../widgets/profile_card.dart';
import '../widgets/settings_section.dart';
import '../widgets/settings_item.dart';
import '../widgets/settings_toggle.dart';
import 'change_password_screen.dart';
import 'forgot_password_screen.dart';

/// Halaman Pengaturan Akun matching Figma design
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationEnabled = true;
  String _selectedLanguage = 'Indonesia';

  void _handleChangePassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ChangePasswordScreen()),
    );
  }

  void _handleForgotPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()),
    );
  }

  void _handleLanguageChange() {
    // TODO: Show language picker dialog
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Pilih Bahasa', style: AppTextStyles.labelSemiBold),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: const Text('Indonesia'),
                  leading: Radio<String>(
                    value: 'Indonesia',
                    groupValue: _selectedLanguage,
                    onChanged: (value) {
                      setState(() {
                        _selectedLanguage = value!;
                      });
                      Navigator.pop(context);
                    },
                  ),
                ),
                ListTile(
                  title: const Text('English'),
                  leading: Radio<String>(
                    value: 'English',
                    groupValue: _selectedLanguage,
                    onChanged: (value) {
                      setState(() {
                        _selectedLanguage = value!;
                      });
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ),
    );
  }

  void _handleSaveChanges() {
    // TODO: Save settings changes
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengaturan berhasil disimpan'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _handleLogout() {
    // Show confirmation dialog
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Keluar Sesi', style: AppTextStyles.labelSemiBold),
            content: Text(
              'Apakah Anda yakin ingin keluar?',
              style: AppTextStyles.bodyMedium,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Batal', style: AppTextStyles.linkPrimary),
              ),
              TextButton(
                onPressed: () {
                  // TODO: Implement logout logic
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Anda telah keluar')),
                  );
                },
                child: Text(
                  'Keluar',
                  style: AppTextStyles.linkPrimary.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'Pengaturan Akun',
          style: AppTextStyles.labelSemiBold.copyWith(fontSize: 18),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.spacing20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Profile Card
                const ProfileCard(
                  name: 'Budi',
                  role: 'Dimsum Bakaran',
                  position: 'Kasir',
                  employeeId: 'RK-2024-0812',
                  email: 'budi.aja@email.com',
                ),

                const SizedBox(height: AppDimensions.spacing24),

                // Security Section
                const SettingsSection(title: 'Security'),
                const SizedBox(height: AppDimensions.spacing12),

                SettingsItem(
                  icon: Icons.lock_outline,
                  title: 'Ubah Password',
                  subtitle: 'Ganti kata sandi akun Anda',
                  onTap: _handleChangePassword,
                ),

                const SizedBox(height: AppDimensions.spacing12),

                SettingsItem(
                  icon: Icons.email_outlined,
                  title: 'Lupa Password',
                  subtitle: 'Reset kata sandi melalui email',
                  onTap: _handleForgotPassword,
                ),

                const SizedBox(height: AppDimensions.spacing24),

                // Basic Settings Section
                const SettingsSection(title: 'Pengaturan'),
                const SizedBox(height: AppDimensions.spacing12),

                SettingsToggle(
                  icon: Icons.notifications_outlined,
                  title: 'Notifikasi Pesanan',
                  subtitle: 'Terima notifikasi untuk pesanan baru',
                  value: _notificationEnabled,
                  onChanged: (value) {
                    setState(() {
                      _notificationEnabled = value;
                    });
                  },
                ),

                const SizedBox(height: AppDimensions.spacing12),

                SettingsItem(
                  icon: Icons.language_outlined,
                  title: 'Bahasa',
                  subtitle: _selectedLanguage,
                  onTap: _handleLanguageChange,
                  showArrow: true,
                ),

                const SizedBox(height: AppDimensions.spacing32),

                // Save Changes Button
                _buildSaveButton(),

                const SizedBox(height: AppDimensions.spacing16),

                // Logout Button
                _buildLogoutButton(),

                const SizedBox(height: AppDimensions.spacing24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      height: AppDimensions.buttonHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 6,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _handleSaveChanges,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          ),
          elevation: 0,
        ),
        child: Text('Simpan Perubahan', style: AppTextStyles.buttonLarge),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return TextButton(
      onPressed: _handleLogout,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.spacing16),
      ),
      child: Text(
        'Keluar Sesi',
        style: AppTextStyles.linkPrimary.copyWith(fontSize: 16),
      ),
    );
  }
}
