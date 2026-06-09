import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/utils/dialog_utils.dart';
import '../../../../data/services/notification_service.dart';
import '../../../../data/services/storage_service.dart';
import '../../../../providers/auth_provider.dart';
import '../../widgets/owner_app_bar.dart';

class PengaturanScreen extends ConsumerStatefulWidget {
  const PengaturanScreen({super.key});

  @override
  ConsumerState<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends ConsumerState<PengaturanScreen> {
  final _storageService = StorageService();
  RealtimeChannel? _userChannel;
  bool _notifikasiPesanan = true;

  static const Color _primaryRed = Color(0xFFB71C1C);
  static const Color _textPrimary = Color(0xFF201A1A);
  static const Color _textSecondary = Color(0xFF534341);

  @override
  void initState() {
    super.initState();
    _loadNotificationSetting();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setupUserRealtime();
    });
  }

  @override
  void dispose() {
    _userChannel?.unsubscribe();
    super.dispose();
  }

  Future<void> _loadNotificationSetting() async {
    final enabled =
        await _storageService.getBool(StorageKeys.notificationsEnabled) ?? true;
    if (!mounted) return;
    setState(() => _notifikasiPesanan = enabled);
  }

  void _setupUserRealtime() {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return;

    _userChannel?.unsubscribe();
    _userChannel = Supabase.instance.client
        .channel('owner_profile_settings_user_${currentUser.id}')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'users',
          callback: (payload) {
            final changedUserId = payload.newRecord['id']?.toString();
            if (changedUserId == currentUser.id) {
              ref.read(authProvider.notifier).refreshCurrentUser();
            }
          },
        );
    _userChannel?.subscribe();
  }

  Future<void> _saveSettings() async {
    await _storageService.setBool(
      StorageKeys.notificationsEnabled,
      _notifikasiPesanan,
    );

    final currentUser = ref.read(currentUserProvider);
    NotificationService().setEnabled(
      _notifikasiPesanan,
      role: currentUser?.role,
    );

    if (!mounted) return;
    await AppDialogs.showStatusDialog(
      context,
      isSuccess: true,
      title: 'Berhasil',
      message: 'Perubahan disimpan.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final username = currentUser?.username ?? 'owner';
    final nama = currentUser?.namaLengkap ?? 'Owner';
    final role = currentUser?.isOwner == true ? 'Owner' : 'Pekerja';
    final branch = 'Dimsum Bakaran';

    return Scaffold(
      backgroundColor: const Color(0xFFFFFDFB), // Match off-white background
      appBar: const OwnerAppBar(title: 'Pengaturan'),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pengaturan Akun',
              style: GoogleFonts.lexend(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'Kelola informasi profil dan keamanan akun\nAnda.',
              style: GoogleFonts.lexend(
                fontSize: 12.sp,
                color: _textSecondary,
                height: 1.4,
              ),
            ),
            SizedBox(height: 24.h),

            // Profil Card
            Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
                border: Border.all(color: Colors.grey[100]!),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 50.w,
                        height: 50.w,
                        decoration: BoxDecoration(
                          color: _primaryRed,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 28.sp,
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nama,
                              style: GoogleFonts.lexend(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                                color: _textPrimary,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              '$branch • $role',
                              style: GoogleFonts.lexend(
                                fontSize: 12.sp,
                                color: _textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Username',
                        style: GoogleFonts.lexend(
                          fontSize: 14.sp,
                          color: _textSecondary,
                        ),
                      ),
                      Text(
                        username,
                        style: GoogleFonts.lexend(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: _textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),

            // Keamanan
            Text(
              'KEAMANAN',
              style: GoogleFonts.lexend(
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
                color: Colors.grey[600],
                letterSpacing: 1.2,
              ),
            ),
            SizedBox(height: 12.h),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
                border: Border.all(color: Colors.grey[100]!),
              ),
              child: Column(
                children: [
                  _buildSettingItem(
                    icon: Icons.lock_outline_rounded,
                    iconBg: const Color(0xFFFFF0F1),
                    iconColor: _primaryRed,
                    title: 'Ubah Password',
                    subtitle: 'Perbarui kata sandi secara berkala',
                    onTap: () {
                      context.push(RouteConstants.ubahPasswordOwner);
                    },
                  ),
                  Divider(height: 1, indent: 70.w, color: Colors.grey[100]),
                  _buildSettingItem(
                    icon: Icons.phone_android_rounded,
                    iconBg: const Color(0xFFFFF0F1),
                    iconColor: _primaryRed,
                    title: 'Lupa Password',
                    subtitle: 'Reset password pekerja dengan no telepon',
                    onTap: () {
                      context.push(RouteConstants.lupaPasswordOwner);
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),

            // Pengaturan Dasar
            Text(
              'PENGATURAN DASAR',
              style: GoogleFonts.lexend(
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
                color: Colors.grey[600],
                letterSpacing: 1.2,
              ),
            ),
            SizedBox(height: 12.h),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
                border: Border.all(color: Colors.grey[100]!),
              ),
              child: Column(
                children: [
                  _buildSettingItem(
                    icon: Icons.notifications_none_rounded,
                    iconBg: Colors.grey[50]!,
                    iconColor: _textSecondary,
                    title: 'Notifikasi Pesanan',
                    subtitle: 'Terima info pesanan baru',
                    trailing: Switch(
                      value: _notifikasiPesanan,
                      onChanged: (val) {
                        setState(() => _notifikasiPesanan = val);
                        _saveSettings();
                      },
                      activeThumbColor: Colors.white,
                      activeTrackColor: _primaryRed,
                      inactiveThumbColor: Colors.white,
                      inactiveTrackColor: Colors.grey[300],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 32.h),

            // Keluar Sesi Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder:
                        (dialogContext) => Dialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(24.w),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: EdgeInsets.all(14.w),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFFEBEE),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.logout_rounded,
                                    color: const Color(0xFFB71C1C),
                                    size: 32.sp,
                                  ),
                                ),
                                SizedBox(height: 16.h),
                                Text(
                                  'Keluar Sesi',
                                  style: GoogleFonts.lexend(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w700,
                                    color: _textPrimary,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  'Apakah Anda yakin ingin keluar dari akun ini?',
                                  style: GoogleFonts.lexend(
                                    fontSize: 13.sp,
                                    color: _textSecondary,
                                    height: 1.5,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 22.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed:
                                            () => Navigator.pop(dialogContext),
                                        style: OutlinedButton.styleFrom(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 12.h,
                                          ),
                                          side: BorderSide(
                                            color: Colors.grey[300]!,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8.r,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'Batal',
                                          style: GoogleFonts.lexend(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w600,
                                            color: _textSecondary,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () async {
                                          final router = GoRouter.of(context);
                                          Navigator.pop(dialogContext); // close dialog
                                          await ref
                                              .read(authProvider.notifier)
                                              .logout();
                                          router.go(RouteConstants.login);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFB71C1C,
                                          ),
                                          foregroundColor: Colors.white,
                                          padding: EdgeInsets.symmetric(
                                            vertical: 12.h,
                                          ),
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8.r,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'Ya, Keluar',
                                          style: GoogleFonts.lexend(
                                            fontSize: 14.sp,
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
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFF0F1),
                  foregroundColor: _primaryRed,
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  'Keluar Sesi',
                  style: GoogleFonts.lexend(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      leading: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(icon, color: iconColor, size: 24.sp),
      ),
      title: Text(
        title,
        style: GoogleFonts.lexend(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: _textPrimary,
        ),
      ),
      subtitle: Padding(
        padding: EdgeInsets.only(top: 4.h),
        child: Text(
          subtitle,
          style: GoogleFonts.lexend(fontSize: 12.sp, color: _textSecondary),
        ),
      ),
      trailing:
          trailing ??
          Icon(
            Icons.chevron_right_rounded,
            color: Colors.grey[300],
            size: 24.sp,
          ),
    );
  }
}
