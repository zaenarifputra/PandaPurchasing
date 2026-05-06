import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../widgets/panda_avatar.dart';

/// Splash Screen - Versi Sederhana
///
/// Versi ini tidak menggunakan Riverpod provider.
/// Hanya delay 3 detik dengan animasi loading bar lalu redirect ke login.
class SplashScreenV2 extends StatefulWidget {
  const SplashScreenV2({super.key});

  @override
  State<SplashScreenV2> createState() => _SplashScreenV2State();
}

class _SplashScreenV2State extends State<SplashScreenV2>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // Setup animation controller
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // Start animation
    _controller.forward();

    // Navigate after animation
    _navigateToLogin();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _navigateToLogin() async {
    // Delay 3 detik
    await Future.delayed(const Duration(milliseconds: 3000));

    // Navigate ke login
    if (mounted) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F0), // Cream/beige background
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 3),

              // Panda Avatar with white circle background
              Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Center(child: PandaAvatar(size: 160)),
              ),

              const SizedBox(height: 48),

              // App Name
              Text(
                'Panda Purchasing',
                style: AppTextStyles.heading1.copyWith(
                  color: const Color(0xFF8B4513), // Brown color
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),

              const SizedBox(height: 12),

              // Subtitle
              Text(
                'Fresh ingredients, faster procurement.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.grey[500],
                  fontSize: 14,
                  letterSpacing: 0.3,
                ),
                textAlign: TextAlign.center,
              ),

              const Spacer(flex: 2),

              // Loading Bar (Horizontal Progress Indicator)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: [
                    AnimatedBuilder(
                      animation: _animation,
                      builder: (context, child) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: _animation.value,
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                            minHeight: 6,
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
                padding: const EdgeInsets.only(bottom: 32),
                child: Text(
                  'versi 1.0.0',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.grey[400],
                    fontSize: 12,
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
