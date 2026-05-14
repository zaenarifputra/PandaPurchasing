import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/notification_provider.dart';
import '../providers/ui_provider.dart';
import '../widgets/notification_item_card.dart';
import '../widgets/profile_bottom_sheet.dart';

/// Halaman Notifikasi Pekerja.
/// Menampilkan alerts terbaru: restock, pesanan masuk, shift selesai, jadwal.
class NotifikasiScreen extends ConsumerWidget {
  const NotifikasiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(pekerjaNotificationsProvider);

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
      body: ListView(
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
              onAction: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${notif.actionLabel} — Coming Soon'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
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
  }
}
