import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

class UbahPasswordScreen extends StatefulWidget {
  const UbahPasswordScreen({super.key});

  @override
  State<UbahPasswordScreen> createState() => _UbahPasswordScreenState();
}

class _UbahPasswordScreenState extends State<UbahPasswordScreen> {
  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  static const Color _primaryRed = Color(0xFFB71C1C);
  static const Color _textPrimary = Color(0xFF201A1A);
  static const Color _textSecondary = Color(0xFF534341);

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
                        hint: 'Masukkan password lama',
                        obscureText: _obscureOld,
                        onToggleObscure: () => setState(() => _obscureOld = !_obscureOld),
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
                        hint: 'Min. 8 karakter',
                        obscureText: _obscureNew,
                        onToggleObscure: () => setState(() => _obscureNew = !_obscureNew),
                      ),
                      SizedBox(height: 8.h),
                      
                      // Password Strength Indicator
                      Row(
                        children: [
                          Expanded(child: _buildStrengthLine(Colors.green[700]!)),
                          SizedBox(width: 4.w),
                          Expanded(child: _buildStrengthLine(Colors.green[700]!)),
                          SizedBox(width: 4.w),
                          Expanded(child: _buildStrengthLine(Colors.grey[300]!)),
                          SizedBox(width: 4.w),
                          Expanded(child: _buildStrengthLine(Colors.grey[300]!)),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Kekuatan password: Sedang',
                        style: GoogleFonts.lexend(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.green[700],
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
                        hint: 'Ulangi password baru',
                        obscureText: _obscureConfirm,
                        onToggleObscure: () => setState(() => _obscureConfirm = !_obscureConfirm),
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
                            Icon(Icons.shield_outlined, color: _primaryRed, size: 20.sp),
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
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Password berhasil diubah')),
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
    required String hint,
    required bool obscureText,
    required VoidCallback onToggleObscure,
  }) {
    return TextFormField(
      obscureText: obscureText,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.lexend(
          color: Colors.grey[400],
          fontSize: 14.sp,
        ),
        suffixIcon: IconButton(
          icon: Icon(
            obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: Colors.grey[500],
            size: 20.sp,
          ),
          onPressed: onToggleObscure,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: 16.h,
        ),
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

  Widget _buildStrengthLine(Color color) {
    return Container(
      height: 4.h,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2.r),
      ),
    );
  }
}
