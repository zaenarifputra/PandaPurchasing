import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/responsive_constants.dart';
import '../../../providers/app_startup_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/panda_avatar.dart';

/// Splash Screen - Versi Sederhana
///
/// Versi ini tidak menggunakan Riverpod provider.
/// Hanya delay 3 detik dengan animasi loading bar lalu redirect ke login.
class SplashScreenV2 extends ConsumerStatefulWidget {
  const SplashScreenV2({super.key});

  @override
  ConsumerState<SplashScreenV2> createState() => _SplashScreenV2State();
}

class _SplashScreenV2State extends ConsumerState<SplashScreenV2>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // Setup animation controller - Durasi 2.8 detik agar splash terlihat dengan baik
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2600),
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // Start animation
    _controller.forward();

    // Start checking auth status
    _handleStartup();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleStartup() async {
    try {
      // Tunggu proses check auth selesai (sudah termasuk delay 2 detik)
      final route = await ref.read(appStartupProvider.future);
      
      // Tambahkan sedikit delay ekstra agar animasi loading bar terlihat selesai
      await Future.delayed(const Duration(milliseconds: 800));

      if (mounted) {
        context.go(route);
      }
    } catch (e) {
      // Fallback ke login jika error
      if (mounted) {
        context.go('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Background putih
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: ResponsiveSpacing.w32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 3),

              // Panda Avatar with white circle background
              Container(
                width: ResponsiveSize.s240,
                height: ResponsiveSize.s240,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 30.r,
                      offset: Offset(0, 10.h),
                    ),
                  ],
                ),
                child: Center(child: PandaAvatar(size: ResponsiveSize.s160)),
              ),

              SizedBox(height: ResponsiveSpacing.s48),

              // App Name
              Text(
                'Panda Purchasing',
                style: AppTextStyles.heading1.copyWith(
                  color: const Color(0xFF8B4513), // Brown color
                  fontSize: ResponsiveFontSize.f26,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),

              SizedBox(height: ResponsiveSpacing.s12),

              // Subtitle
              Text(
                'Fresh ingredients, faster procurement.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.grey[500],
                  fontSize: ResponsiveFontSize.f14,
                  letterSpacing: 0.3,
                ),
                textAlign: TextAlign.center,
              ),

              const Spacer(flex: 2),

              // Loading Bar (Horizontal Progress Indicator)
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveSpacing.w40,
                ),
                child: Column(
                  children: [
                    AnimatedBuilder(
                      animation: _animation,
                      builder: (context, child) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(
                            ResponsiveRadius.r10,
                          ),
                          child: LinearProgressIndicator(
                            value: _animation.value,
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                            minHeight: 6.h,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 1),

              // Version
              Padding(
                padding: EdgeInsets.only(bottom: ResponsiveSpacing.s32),
                child: Text(
                  'versi 1.0.0',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.grey[400],
                    fontSize: ResponsiveFontSize.f12,
                    letterSpacing: 0.5,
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
