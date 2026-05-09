import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

class LupaPasswordScreen extends StatelessWidget {
  const LupaPasswordScreen({super.key});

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
          'Lupa Password',
          style: GoogleFonts.lexend(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: _primaryRed,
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
                        'Atur Ulang Kata Sandi',
                        style: GoogleFonts.lexend(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w700,
                          color: _textPrimary,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        'Masukkan email Anda untuk\nmenerima tautan pemulihan kata\nsandi.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.lexend(
                          fontSize: 14.sp,
                          color: _textSecondary,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: 40.h),

                      // Email Input
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Email Terdaftar',
                          style: GoogleFonts.lexend(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w500,
                            color: _textSecondary,
                          ),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      TextFormField(
                        decoration: InputDecoration(
                          hintText: 'nama@email.com',
                          hintStyle: GoogleFonts.lexend(
                            color: Colors.grey[400],
                            fontSize: 14.sp,
                          ),
                          suffixIcon: Icon(
                            Icons.email_outlined,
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
                      SizedBox(height: 24.h),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Tautan dikirim ke email')),
                            );
                            context.pop();
                          },
                          icon: Text(
                            'Kirim Tautan Pemulihan',
                            style: GoogleFonts.lexend(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          label: Icon(Icons.send_rounded, size: 18.sp),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryRed,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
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
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Kembali ke ',
                          style: GoogleFonts.lexend(
                            fontSize: 14.sp,
                            color: _textSecondary,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.pop(),
                          child: Text(
                            'Halaman Login',
                            style: GoogleFonts.lexend(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: _primaryRed,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 30.w,
                          height: 1,
                          color: Colors.grey[300],
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          child: Text(
                            'SECURITY ESSENTIALS',
                            style: GoogleFonts.lexend(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey[400],
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                        Container(
                          width: 30.w,
                          height: 1,
                          color: Colors.grey[300],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
