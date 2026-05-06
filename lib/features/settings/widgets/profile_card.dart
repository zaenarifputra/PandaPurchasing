import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_dimensions.dart';

/// Profile card widget untuk menampilkan informasi user
class ProfileCard extends StatelessWidget {
  final String name;
  final String role;
  final String position;
  final String employeeId;
  final String email;
  final String? avatarUrl;

  const ProfileCard({
    super.key,
    required this.name,
    required this.role,
    required this.position,
    required this.employeeId,
    required this.email,
    this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacing20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Avatar
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.avatarBackground,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
            child:
                avatarUrl != null
                    ? ClipOval(
                      child: Image.network(
                        avatarUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.person,
                            size: 40,
                            color: AppColors.textTertiary,
                          );
                        },
                      ),
                    )
                    : const Icon(
                      Icons.person,
                      size: 40,
                      color: AppColors.textTertiary,
                    ),
          ),

          const SizedBox(height: AppDimensions.spacing12),

          // Name
          Text(
            name,
            style: AppTextStyles.labelSemiBold.copyWith(fontSize: 20),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: AppDimensions.spacing4),

          // Role and Position
          Text(
            '$role • $position',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: AppDimensions.spacing16),

          // Divider
          Container(height: 1, color: AppColors.border),

          const SizedBox(height: AppDimensions.spacing16),

          // Employee ID
          _buildInfoRow(
            icon: Icons.badge_outlined,
            label: 'ID Pekerja',
            value: employeeId,
          ),

          const SizedBox(height: AppDimensions.spacing12),

          // Email
          _buildInfoRow(
            icon: Icons.email_outlined,
            label: 'Email',
            value: email,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: AppDimensions.spacing8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.labelSemiBold.copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
