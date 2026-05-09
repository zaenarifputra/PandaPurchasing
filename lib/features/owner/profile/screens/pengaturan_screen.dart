import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../providers/auth_provider.dart';
import '../../widgets/owner_app_bar.dart';

class PengaturanScreen extends ConsumerStatefulWidget {
  const PengaturanScreen({super.key});

  @override
  ConsumerState<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends ConsumerState<PengaturanScreen> {
  bool _notifikasiPesanan = true;
  final String _selectedLanguage = 'Indonesia';

  static const Color _primaryRed = Color(0xFFB71C1C);
  static const Color _textPrimary = Color(0xFF201A1A);
  static const Color _textSecondary = Color(0xFF534341);

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final email = currentUser?.email ?? 'Owner.aja@email.com';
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
                        'Email',
                        style: GoogleFonts.lexend(
                          fontSize: 14.sp,
                          color: _textSecondary,
                        ),
                      ),
                      Text(
                        email,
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
                    icon: Icons.help_outline_rounded,
                    iconBg: const Color(0xFFFFF0F1),
                    iconColor: _primaryRed,
                    title: 'Lupa Password',
                    subtitle: 'Bantuan pemulihan akun',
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
                      },
                      activeColor: Colors.white,
                      activeTrackColor: _primaryRed,
                      inactiveThumbColor: Colors.white,
                      inactiveTrackColor: Colors.grey[300],
                    ),
                  ),
                  Divider(height: 1, indent: 70.w, color: Colors.grey[100]),
                  _buildSettingItem(
                    icon: Icons.language_rounded,
                    iconBg: Colors.grey[50]!,
                    iconColor: _textSecondary,
                    title: 'Bahasa',
                    subtitle: _selectedLanguage,
                    trailing: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Colors.grey[400],
                      size: 24.sp,
                    ),
                    onTap: () {
                      // Show language picker if needed
                    },
                  ),
                ],
              ),
            ),

            SizedBox(height: 32.h),

            // Simpan Perubahan Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Perubahan disimpan')),
                  );
                  context.pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryRed,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  'Simpan Perubahan',
                  style: GoogleFonts.lexend(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.h),

            // Keluar Sesi TextButton
            Center(
              child: TextButton(
                onPressed: () {
                  // Show logout confirm logic
                  ref.read(authProvider.notifier).logout();
                  context.go(RouteConstants.login);
                },
                child: Text(
                  'Keluar Sesi',
                  style: GoogleFonts.lexend(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: _primaryRed,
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
          style: GoogleFonts.lexend(
            fontSize: 12.sp,
            color: _textSecondary,
          ),
        ),
      ),
      trailing: trailing ??
          Icon(
            Icons.chevron_right_rounded,
            color: Colors.grey[300],
            size: 24.sp,
          ),
    );
  }
}
