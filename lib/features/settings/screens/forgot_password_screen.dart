import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../providers/auth_provider.dart';

/// Screen untuk reset password via nomor telepon (Pekerja Settings)
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _phoneController = TextEditingController();
  bool _isLoading = false;

  static const Color _primaryRed = Color(0xFFB71C1C);
  static const Color _textPrimary = Color(0xFF201A1A);
  static const Color _textSecondary = Color(0xFF534341);
  static const String _emailDomain = 'pandapurchasing.com';

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleSendResetEmail() async {
    final phone = _phoneController.text.trim();

    if (phone.isEmpty) {
      _showPopUp(
        'Validasi Gagal',
        'Mohon masukkan nomor telepon.',
        false,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Cari user berdasarkan nomor telepon
      final authRepo = ref.read(authRepositoryProvider);
      final user = await authRepo.findUserByPhone(phone);

      // Generate email internal dari username
      final email = '${user.username}@$_emailDomain';

      // Panggil Supabase resetPasswordForEmail
      await Supabase.instance.client.auth.resetPasswordForEmail(email);

      setState(() {
        _isLoading = false;
      });

      if (!mounted) return;
      _showPopUp(
        'Berhasil',
        'Permintaan reset password telah diproses.\nSilakan hubungi admin untuk mendapatkan password baru.',
        true,
      );
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;

      String errorMsg = e.toString().replaceAll('Exception: ', '');
      if (errorMsg.contains('Nomor HP tidak ditemukan')) {
        errorMsg = 'Nomor telepon tidak terdaftar.';
      }
      _showPopUp('Gagal', 'Gagal mengirim reset: $errorMsg', false);
    }
  }

  void _showPopUp(String title, String message, bool isSuccess) {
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
                    decoration: BoxDecoration(
                      color:
                          isSuccess
                              ? const Color(0xFFE8F5E9)
                              : const Color(0xFFFFEBEE),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isSuccess
                          ? Icons.check_circle_rounded
                          : Icons.error_outline_rounded,
                      color: isSuccess ? Colors.green[600] : _primaryRed,
                      size: 32.sp,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    title,
                    style: GoogleFonts.lexend(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: _textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    message,
                    style: GoogleFonts.lexend(
                      fontSize: 13.sp,
                      color: _textSecondary,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 22.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        if (isSuccess) Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isSuccess ? Colors.green[600] : _primaryRed,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                      child: Text(
                        isSuccess ? 'Selesai' : 'Tutup',
                        style: GoogleFonts.lexend(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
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
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDFB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFDFB),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _primaryRed),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Lupa Password',
          style: GoogleFonts.lexend(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: _primaryRed,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(height: 40.h),

                      // Icon Circle
                      Container(
                        width: 80.w,
                        height: 80.w,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFF0F1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.lock_reset_rounded,
                          color: _primaryRed,
                          size: 40.sp,
                        ),
                      ),
                      SizedBox(height: 24.h),

                      // Title & Description
                      Text(
                        'Reset Password',
                        style: GoogleFonts.lexend(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w700,
                          color: _textPrimary,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        'Masukkan nomor telepon Anda untuk\nmereset password akun.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.lexend(
                          fontSize: 14.sp,
                          color: _textSecondary,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: 40.h),

                      // Phone Input
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Nomor Telepon',
                          style: GoogleFonts.lexend(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w500,
                            color: _textSecondary,
                          ),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: GoogleFonts.lexend(
                          fontSize: 14.sp,
                          color: _textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Masukkan nomor telepon Anda',
                          hintStyle: GoogleFonts.lexend(
                            color: Colors.grey[400],
                            fontSize: 14.sp,
                          ),
                          prefixIcon: Icon(
                            Icons.phone_android_rounded,
                            color: Colors.grey[400],
                            size: 20.sp,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 16.h,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: BorderSide(color: Colors.grey[200]!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: BorderSide(color: Colors.grey[200]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: const BorderSide(color: _primaryRed),
                          ),
                        ),
                      ),
                      SizedBox(height: 32.h),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed:
                              _isLoading ? null : _handleSendResetEmail,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryRed,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: _primaryRed.withValues(
                              alpha: 0.6,
                            ),
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child:
                              _isLoading
                                  ? SizedBox(
                                    width: 22.w,
                                    height: 22.w,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                  : Text(
                                    'Kirim Permintaan Reset',
                                    style: GoogleFonts.lexend(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                        ),
                      ),
                      SizedBox(height: 20.h),

                      // Back
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          'Kembali ke Pengaturan',
                          style: GoogleFonts.lexend(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: _primaryRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom Info
              Padding(
                padding: EdgeInsets.only(bottom: 24.h),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(14.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0F1),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: _primaryRed,
                        size: 18.sp,
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Text(
                          'Hubungi owner atau admin untuk mendapatkan password baru Anda.',
                          style: GoogleFonts.lexend(
                            fontSize: 11.sp,
                            color: _textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
