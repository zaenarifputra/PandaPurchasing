import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Panda Avatar Widget
///
/// Widget untuk menampilkan avatar panda mascot.
/// Digunakan di berbagai auth screens.
class PandaAvatar extends StatelessWidget {
  final double size;

  const PandaAvatar({super.key, this.size = 112});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/panda_mascot.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            // Fallback jika image tidak ada
            return Container(
              color: AppColors.background,
              child: Icon(
                Icons.person,
                size: size * 0.6,
                color: AppColors.primary,
              ),
            );
          },
        ),
      ),
    );
  }
}
