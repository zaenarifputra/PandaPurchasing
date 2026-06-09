import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/route_constants.dart';
import '../../../core/utils/dialog_utils.dart';
import '../../../providers/auth_provider.dart';
import '../widgets/profile_card.dart';
import '../widgets/settings_section.dart';
import '../widgets/settings_item.dart';
import '../widgets/settings_toggle.dart';
import 'change_password_screen.dart';
import 'forgot_password_screen.dart';
import '../../../core/constants/storage_keys.dart';
import '../../../data/services/notification_service.dart';
import '../../../data/services/storage_service.dart';

/// Halaman Pengaturan Akun matching Figma design
class SettingsScreen extends ConsumerStatefulWidget {
  final VoidCallback? onBack;
  const SettingsScreen({super.key, this.onBack});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _storageService = StorageService();
  bool _notificationEnabled = true;
  String _selectedLanguage = 'Indonesia';

  @override
  void initState() {
    super.initState();
    _loadNotificationSetting();
  }

  Future<void> _loadNotificationSetting() async {
    final enabled =
        await _storageService.getBool(StorageKeys.notificationsEnabled) ?? true;
    if (!mounted) return;
    setState(() => _notificationEnabled = enabled);
  }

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
                  leading: _selectedLanguage == 'Indonesia'
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : const Icon(Icons.circle_outlined),
                  onTap: () {
                    setState(() {
                      _selectedLanguage = 'Indonesia';
                    });
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: const Text('English'),
                  leading: _selectedLanguage == 'English'
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : const Icon(Icons.circle_outlined),
                  onTap: () {
                    setState(() {
                      _selectedLanguage = 'English';
                    });
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
    );
  }

  Future<void> _handleSaveChanges() async {
    await _storageService.setBool(
      StorageKeys.notificationsEnabled,
      _notificationEnabled,
    );

    final currentUser = ref.read(currentUserProvider);
    NotificationService().setEnabled(
      _notificationEnabled,
      role: currentUser?.role,
    );

    if (!mounted) return;
    AppDialogs.showStatusDialog(
      context,
      isSuccess: true,
      title: 'Berhasil',
      message: 'Pengaturan berhasil disimpan.',
    );
  }

  void _handleLogout() {
    showDialog(
      context: context,
      barrierDismissible: false,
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
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFEBEE),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.logout_rounded,
                      color: Color(0xFFB71C1C),
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Keluar Sesi',
                    style: AppTextStyles.heading1.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Apakah Anda yakin ingin keluar dari akun ini?',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: BorderSide(color: Colors.grey[300]!),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'Batal',
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            final router = GoRouter.of(context);
                            Navigator.pop(dialogContext); // close dialog
                            await ref.read(authProvider.notifier).logout();
                            router.go(RouteConstants.login);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFB71C1C),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'Ya, Keluar',
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final nama = currentUser?.namaLengkap ?? 'Pekerja';
    final role = currentUser?.role.toUpperCase() ?? 'KASIR';
    final email =
        currentUser?.email ??
        '${currentUser?.username ?? "pekerja"}@pandapurchasing.com';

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
          onPressed: widget.onBack ?? () => Navigator.pop(context),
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
                ProfileCard(
                  name: nama,
                  role: 'Dimsum Bakaran',
                  position: role,
                  employeeId:
                      'ID: ${currentUser?.id.substring(0, 8).toUpperCase() ?? "P-001"}',
                  email: email,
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
                  icon: Icons.phone_android_outlined,
                  title: 'Lupa Password',
                  subtitle: 'Reset kata sandi melalui nomor telepon',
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
