import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/route_constants.dart';
import '../../../providers/auth_provider.dart';
import '../providers/ui_provider.dart';

/// Profile Bottom Sheet untuk Pekerja
/// Digunakan di semua screen pekerja saat tap icon panda
void showPekerjaProfileBottomSheet(
  BuildContext context,
  WidgetRef ref,
  dynamic currentUser,
) {
  // Get current user from provider if not provided
  final user = currentUser ?? ref.read(currentUserProvider);
  final rootContext = context;

  showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFFFFF7F2),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              // Avatar with profile image
              Container(
                width: 72,
                height: 72,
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
                    'assets/images/image-profile.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Name
              Text(
                user?.namaLengkap ?? 'Pekerja',
                style: AppTextStyles.heading1.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              // Role Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Text(
                      'PEKERJA',
                      style: AppTextStyles.labelSemiBold.copyWith(
                        fontSize: 10,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Dimsum Bakaran',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              // Menu Items
              _buildBottomSheetMenuItem(
                context: context,
                ref: ref,
                icon: Icons.settings_outlined,
                title: 'Pengaturan Profil',
                onTap: () {
                  Navigator.pop(sheetContext); // Close bottom sheet
                  ref.read(showSettingsProvider.notifier).state = true;
                },
              ),
              const SizedBox(height: 12),
              _buildBottomSheetMenuItem(
                context: context,
                ref: ref,
                icon: Icons.help_outline,
                title: 'Bantuan',
                onTap: () {
                  Navigator.pop(sheetContext);
                  // TODO: Navigate to help screen
                },
              ),
              const SizedBox(height: 12),
              _buildBottomSheetMenuItem(
                context: context,
                ref: ref,
                icon: Icons.logout,
                title: 'Keluar',
                isDestructive: true,
                onTap: () {
                  Navigator.pop(sheetContext);
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (rootContext.mounted) {
                      _showLogoutConfirmation(rootContext, ref);
                    }
                  });
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      );
    },
  );
}

Widget _buildBottomSheetMenuItem({
  required BuildContext context,
  required WidgetRef ref,
  required IconData icon,
  required String title,
  required VoidCallback onTap,
  bool isDestructive = false,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              isDestructive
                  ? Colors.red.withValues(alpha: 0.1)
                  : Colors.grey.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isDestructive ? Colors.red : AppColors.textPrimary,
            size: 22,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.bodyMedium.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: isDestructive ? Colors.red : AppColors.textPrimary,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right,
            color:
                isDestructive
                    ? Colors.red.withValues(alpha: 0.5)
                    : Colors.grey[400],
            size: 20,
          ),
        ],
      ),
    ),
  );
}

void _showLogoutConfirmation(BuildContext context, WidgetRef ref) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      var isLoggingOut = false;

      return StatefulBuilder(
        builder:
            (dialogContext, setDialogState) => Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 28),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFEBEE),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.logout_rounded,
                          color: Color(0xFFB71C1C),
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Keluar Sesi',
                        style: AppTextStyles.heading1.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Anda akan keluar dari akun pekerja di perangkat ini.',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.45,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              child: OutlinedButton(
                                onPressed:
                                    isLoggingOut
                                        ? null
                                        : () => Navigator.pop(dialogContext),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: Colors.grey.shade300),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  'Batal',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              child: ElevatedButton(
                                onPressed:
                                    isLoggingOut
                                        ? null
                                        : () async {
                                          final router = GoRouter.of(context);
                                          setDialogState(
                                            () => isLoggingOut = true,
                                          );
                                          await ref
                                              .read(authProvider.notifier)
                                              .logout();
                                          if (dialogContext.mounted) {
                                            Navigator.pop(dialogContext);
                                          }
                                          router.go(RouteConstants.login);
                                        },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFB71C1C),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child:
                                    isLoggingOut
                                        ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                        : Text(
                                          'Keluar',
                                          style: AppTextStyles.bodyMedium
                                              .copyWith(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w800,
                                                color: Colors.white,
                                              ),
                                        ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
      );
    },
  );
}
