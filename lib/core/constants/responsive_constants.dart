import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Responsive Constants
///
/// Helper class untuk responsive sizing menggunakan ScreenUtil.
/// Gunakan class ini untuk consistency di seluruh aplikasi.
///
/// Usage:
/// - ResponsiveSpacing.s16 untuk spacing 16
/// - ResponsiveFontSize.f16 untuk font size 16
/// - ResponsiveSize.s100 untuk size 100
class ResponsiveSpacing {
  ResponsiveSpacing._();

  // Vertical Spacing
  static double get s4 => 4.h;
  static double get s8 => 8.h;
  static double get s12 => 12.h;
  static double get s16 => 16.h;
  static double get s20 => 20.h;
  static double get s24 => 24.h;
  static double get s32 => 32.h;
  static double get s40 => 40.h;
  static double get s48 => 48.h;
  static double get s56 => 56.h;
  static double get s64 => 64.h;
  static double get s80 => 80.h;

  // Horizontal Spacing
  static double get w4 => 4.w;
  static double get w8 => 8.w;
  static double get w12 => 12.w;
  static double get w16 => 16.w;
  static double get w20 => 20.w;
  static double get w24 => 24.w;
  static double get w32 => 32.w;
  static double get w40 => 40.w;
  static double get w48 => 48.w;
}

class ResponsiveFontSize {
  ResponsiveFontSize._();

  static double get f10 => 10.sp;
  static double get f11 => 11.sp;
  static double get f12 => 12.sp;
  static double get f13 => 13.sp;
  static double get f14 => 14.sp;
  static double get f16 => 16.sp;
  static double get f18 => 18.sp;
  static double get f20 => 20.sp;
  static double get f22 => 22.sp;
  static double get f24 => 24.sp;
  static double get f26 => 26.sp;
  static double get f28 => 28.sp;
  static double get f32 => 32.sp;
}

class ResponsiveSize {
  ResponsiveSize._();

  static double get s16 => 16.r;
  static double get s20 => 20.r;
  static double get s24 => 24.r;
  static double get s32 => 32.r;
  static double get s40 => 40.r;
  static double get s48 => 48.r;
  static double get s56 => 56.r;
  static double get s64 => 64.r;
  static double get s80 => 80.r;
  static double get s100 => 100.r;
  static double get s112 => 112.r;
  static double get s120 => 120.r;
  static double get s160 => 160.r;
  static double get s240 => 240.r;
}

class ResponsiveRadius {
  ResponsiveRadius._();

  static double get r4 => 4.r;
  static double get r6 => 6.r;
  static double get r8 => 8.r;
  static double get r10 => 10.r;
  static double get r12 => 12.r;
  static double get r16 => 16.r;
  static double get r20 => 20.r;
  static double get r24 => 24.r;
}
