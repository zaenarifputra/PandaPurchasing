import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../providers/auth_provider.dart';

class UbahPasswordScreen extends ConsumerStatefulWidget {
  const UbahPasswordScreen({super.key});

  @override
  ConsumerState<UbahPasswordScreen> createState() => _UbahPasswordScreenState();
}

class _UbahPasswordScreenState extends ConsumerState<UbahPasswordScreen> {
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  static const Color _primaryRed = Color(0xFFB71C1C);
  static const Color _textPrimary = Color(0xFF201A1A);
  static const Color _textSecondary = Color(0xFF534341);
  static const String _emailDomain = 'pandapurchasing.com';

  int get _strengthScore {
    final password = _newPasswordController.text;
    if (password.isEmpty) return 0;

    var score = 0;
    if (password.length >= 8) score++;
    if (RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'\d').hasMatch(password)) score++;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) score++;
    return score.clamp(1, 4);
  }

  Color get _strengthColor {
    if (_strengthScore <= 1) return Colors.red[700]!;
    if (_strengthScore <= 3) return Colors.amber[700]!;
    return Colors.green[700]!;
  }

  String get _strengthLabel {
    if (_strengthScore == 0) return 'Belum diisi';
    if (_strengthScore <= 1) return 'Lemah';
    if (_strengthScore <= 3) return 'Sedang';
    return 'Kuat';
  }

  bool get _canSubmit =>
      !_isLoading &&
      _oldPasswordController.text.isNotEmpty &&
      _newPasswordController.text.isNotEmpty &&
      _confirmPasswordController.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _newPasswordController.addListener(() => setState(() {}));
    _oldPasswordController.addListener(() => setState(() {}));
    _confirmPasswordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submitPasswordChange() async {
    final oldPassword = _oldPasswordController.text;
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (newPassword.length < 8) {
      _showPopUp('Gagal', 'Password baru minimal 8 karakter', false);
      return;
    }

    if (newPassword != confirmPassword) {
      _showPopUp('Gagal', 'Konfirmasi password baru belum cocok', false);
      return;
    }

    if (_strengthScore < 2) {
      _showPopUp('Gagal', 'Password masih terlalu lemah', false);
      return;
    }

    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) {
      _showPopUp('Gagal', 'User tidak ditemukan', false);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final supabase = Supabase.instance.client;
      final email = '${currentUser.username}@$_emailDomain';

      await supabase.auth.signInWithPassword(
        email: email,
        password: oldPassword,
      );
      await supabase.auth.updateUser(UserAttributes(password: newPassword));

      if (!mounted) return;
      _showPopUp('Berhasil', 'Password Anda telah berhasil diubah.', true, onClose: () {
        if (mounted) context.pop();
      });
    } on AuthException catch (e) {
      if (!mounted) return;
      final message =
          e.message.toLowerCase().contains('invalid login credentials')
              ? 'Password lama yang Anda masukkan salah.'
              : 'Gagal mengubah password: ${e.message}';
      _showPopUp('Gagal', message, false);
    } catch (e) {
      if (!mounted) return;
      _showPopUp('Terjadi Kesalahan', 'Gagal mengubah password: $e', false);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showPopUp(String title, String message, bool isSuccess, {VoidCallback? onClose}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSuccess ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                color: isSuccess ? Colors.green[600] : const Color(0xFFB71C1C),
                size: 64.sp,
              ),
              SizedBox(height: 16.h),
              Text(
                title,
                style: GoogleFonts.lexend(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF201A1A),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              Text(
                message,
                style: GoogleFonts.lexend(
                  fontSize: 14.sp,
                  color: const Color(0xFF534341),
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    if (onClose != null) onClose();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB71C1C),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    elevation: 0,
                  ),
                  child: Text(
                    'Tutup',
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
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Ubah Password',
          style: GoogleFonts.lexend(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: _textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded, color: _primaryRed),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 16.h),
                      Text(
                        'Gunakan kata sandi yang kuat untuk\nmenjaga keamanan akun Anda.',
                        style: GoogleFonts.lexend(
                          fontSize: 14.sp,
                          color: _textSecondary,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: 24.h),

                      // Password Saat Ini
                      Text(
                        'Password Saat Ini',
                        style: GoogleFonts.lexend(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: _textPrimary,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      _buildPasswordField(
                        controller: _oldPasswordController,
                        hint: 'Masukkan password lama',
                        obscureText: _obscureOld,
                        onToggleObscure:
                            () => setState(() => _obscureOld = !_obscureOld),
                      ),
                      SizedBox(height: 20.h),

                      // Password Baru
                      Text(
                        'Password Baru',
                        style: GoogleFonts.lexend(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: _textPrimary,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      _buildPasswordField(
                        controller: _newPasswordController,
                        hint: 'Min. 8 karakter',
                        obscureText: _obscureNew,
                        onToggleObscure:
                            () => setState(() => _obscureNew = !_obscureNew),
                      ),
                      SizedBox(height: 8.h),

                      // Password Strength Indicator
                      Row(
                        children: [
                          Expanded(child: _buildStrengthLine(1)),
                          SizedBox(width: 4.w),
                          Expanded(child: _buildStrengthLine(2)),
                          SizedBox(width: 4.w),
                          Expanded(child: _buildStrengthLine(3)),
                          SizedBox(width: 4.w),
                          Expanded(child: _buildStrengthLine(4)),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Kekuatan password: $_strengthLabel',
                        style: GoogleFonts.lexend(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color:
                              _strengthScore == 0
                                  ? Colors.grey[500]
                                  : _strengthColor,
                        ),
                      ),
                      SizedBox(height: 20.h),

                      // Konfirmasi Password Baru
                      Text(
                        'Konfirmasi Password Baru',
                        style: GoogleFonts.lexend(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: _textPrimary,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      _buildPasswordField(
                        controller: _confirmPasswordController,
                        hint: 'Ulangi password baru',
                        obscureText: _obscureConfirm,
                        onToggleObscure:
                            () => setState(
                              () => _obscureConfirm = !_obscureConfirm,
                            ),
                      ),
                      SizedBox(height: 24.h),

                      // Tips Keamanan
                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0F1),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.shield_outlined,
                              color: _primaryRed,
                              size: 20.sp,
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tips Keamanan',
                                    style: GoogleFonts.lexend(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w600,
                                      color: _textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Pastikan password Anda terdiri dari kombinasi huruf besar, kecil, angka, dan simbol.',
                                    style: GoogleFonts.lexend(
                                      fontSize: 12.sp,
                                      color: _textSecondary,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Submit Button
              Padding(
                padding: EdgeInsets.only(bottom: 24.h, top: 16.h),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _canSubmit ? _submitPasswordChange : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryRed,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child:
                        _isLoading
                            ? SizedBox(
                              width: 20.w,
                              height: 20.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                            : Text(
                              'Simpan Kata Sandi',
                              style: GoogleFonts.lexend(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                              ),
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

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hint,
    required bool obscureText,
    required VoidCallback onToggleObscure,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.lexend(color: Colors.grey[400], fontSize: 14.sp),
        suffixIcon: IconButton(
          icon: Icon(
            obscureText
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: Colors.grey[500],
            size: 20.sp,
          ),
          onPressed: onToggleObscure,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFB71C1C)),
        ),
      ),
    );
  }

  Widget _buildStrengthLine(int index) {
    final isActive = _strengthScore >= index;
    return Container(
      height: 4.h,
      decoration: BoxDecoration(
        color: isActive ? _strengthColor : Colors.grey[300],
        borderRadius: BorderRadius.circular(2.r),
      ),
    );
  }
}
