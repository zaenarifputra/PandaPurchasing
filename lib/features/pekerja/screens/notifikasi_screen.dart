import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/notification_provider.dart';
import '../providers/ui_provider.dart';
import '../widgets/notification_item_card.dart';
import '../widgets/profile_bottom_sheet.dart';
import '../models/notification_model.dart';

/// Halaman Notifikasi Pekerja.
/// Menampilkan alerts terbaru dari database (app_notifications).
class NotifikasiScreen extends ConsumerWidget {
  const NotifikasiScreen({super.key});

  void _handleNotificationAction(
    BuildContext context,
    WidgetRef ref,
    PekerjaNotification notif,
  ) {
    // Dismiss notification overlay
    ref.read(showNotifikasiProvider.notifier).state = false;

    // Navigate to the correct tab based on notification type
    switch (notif.type) {
      case NotificationType.restock:
        // Switch to Produk tab (index 3) for stock-related notifications
        ref.read(pekerjaShellIndexProvider.notifier).state = 3;
        break;
      case NotificationType.order:
        // Switch to Riwayat tab (index 2) for order/transaction notifications
        ref.read(pekerjaShellIndexProvider.notifier).state = 2;
        break;
      case NotificationType.shift:
      case NotificationType.schedule:
        // Stay on Dashboard (index 0)
        ref.read(pekerjaShellIndexProvider.notifier).state = 0;
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(pekerjaNotificationsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: GestureDetector(
          onTap: () {
            showPekerjaProfileBottomSheet(context, ref, null);
          },
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Image.asset(
              'assets/images/panda_mascot.png',
              fit: BoxFit.contain,
              errorBuilder:
                  (_, __, ___) => const Icon(
                    Icons.pets,
                    color: AppColors.primary,
                    size: 28,
                  ),
            ),
          ),
        ),
        title: Text(
          'Notifikasi',
          style: AppTextStyles.heading1.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications, size: 26),
            color: AppColors.primary,
            onPressed: () {
              ref.read(showNotifikasiProvider.notifier).state = false;
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: notificationsAsync.when(
        data: (notifications) {
          if (notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off_outlined,
                    size: 48,
                    color: AppColors.textSecondary.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada notifikasi',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 14,
                      color: AppColors.textSecondary.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(pekerjaNotificationsProvider);
            },
            color: AppColors.primary,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // Section header
                Text(
                  'Alerts Terbaru',
                  style: AppTextStyles.heading1.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 16),

                // Notification cards
                ...notifications.map(
                  (notif) => NotificationItemCard(
                    notification: notif,
                    onAction: () =>
                        _handleNotificationAction(context, ref, notif),
                  ),
                ),

                // Empty state footer
                const SizedBox(height: 24),
                Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.notifications_off_outlined,
                        size: 36,
                        color: AppColors.textSecondary.withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No more notifications for today',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontSize: 13,
                          color: AppColors.textSecondary.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: AppColors.error,
              ),
              const SizedBox(height: 12),
              Text(
                'Gagal memuat notifikasi',
                style: AppTextStyles.heading2.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => ref.invalidate(pekerjaNotificationsProvider),
                child: Text(
                  'Coba Lagi',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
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
