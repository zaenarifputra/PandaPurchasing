import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/dialog_utils.dart';
import '../../../data/services/app_notification_service.dart';
import '../../../data/services/storage_service.dart';
import '../providers/notification_provider.dart';
import '../providers/ui_provider.dart';
import '../widgets/notification_item_card.dart';
import '../widgets/profile_bottom_sheet.dart';
import '../models/notification_model.dart';

/// Halaman Notifikasi Pekerja.
/// Menampilkan alerts terbaru dari database (app_notifications).
class NotifikasiScreen extends ConsumerStatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  ConsumerState<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends ConsumerState<NotifikasiScreen> {
  final _notificationService = AppNotificationService();
  final _storageService = StorageService();

  List<({String label, NotificationType type})> get _categories => const [
    (label: 'TRANSAKSI', type: NotificationType.order),
    (label: 'STOK & RESTOCK', type: NotificationType.restock),
    (label: 'PRODUK', type: NotificationType.schedule),
    (label: 'LAINNYA', type: NotificationType.shift),
  ];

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
        ref.read(pekerjaShellIndexProvider.notifier).state = 3;
        break;
      case NotificationType.order:
        ref.read(pekerjaShellIndexProvider.notifier).state = 2;
        break;
      case NotificationType.shift:
      case NotificationType.schedule:
        ref.read(pekerjaShellIndexProvider.notifier).state = 0;
        break;
    }
  }

  /// Delete all notifications
  Future<void> _deleteAllNotifications() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text('Hapus Semua Notifikasi'),
            content: const Text(
              'Apakah Anda yakin ingin menghapus semua notifikasi? Tindakan ini tidak dapat dibatalkan.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text('Batal', style: TextStyle(color: Colors.grey[600])),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[600],
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Hapus Semua'),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      final notifications =
          ref.read(pekerjaNotificationsProvider).asData?.value;
      if (notifications == null || notifications.isEmpty) return;
      await _dismissNotifications(notifications);
      _showStatusPopup('Semua notifikasi dihapus');
    }
  }

  /// Mark all notifications as read
  Future<void> _markAllAsRead() async {
    final notifications = ref.read(pekerjaNotificationsProvider).asData?.value;
    if (notifications == null || notifications.isEmpty) return;

    final currentRead =
        (await _storageService.getStringList(
          pekerjaReadNotificationIdsKey,
        ))?.toSet() ??
        <String>{};
    currentRead.addAll(notifications.map((notification) => notification.id));
    await _storageService.setStringList(
      pekerjaReadNotificationIdsKey,
      currentRead.toList(),
    );

    ref.invalidate(pekerjaNotificationsProvider);
    ref.read(pekerjaNotificationBadgeProvider.notifier).state = false;
    _showStatusPopup('Semua notifikasi ditandai sudah dibaca');
  }

  Future<void> _markAsRead(PekerjaNotification notif) async {
    if (notif.isRead) return;
    final currentRead =
        (await _storageService.getStringList(
          pekerjaReadNotificationIdsKey,
        ))?.toSet() ??
        <String>{};
    currentRead.add(notif.id);
    await _storageService.setStringList(
      pekerjaReadNotificationIdsKey,
      currentRead.toList(),
    );
    ref.invalidate(pekerjaNotificationsProvider);
  }

  Future<void> _dismissNotifications(
    List<PekerjaNotification> notifications,
  ) async {
    final dismissed =
        (await _storageService.getStringList(
          pekerjaDismissedNotificationIdsKey,
        ))?.toSet() ??
        <String>{};
    dismissed.addAll(notifications.map((notification) => notification.id));
    final currentNotifications =
        ref.read(pekerjaNotificationsProvider).asData?.value ?? [];
    for (final notification in notifications) {
      dismissed.addAll(
        currentNotifications
            .where(
              (candidate) =>
                  pekerjaNotificationDedupeKey(candidate) ==
                  pekerjaNotificationDedupeKey(notification),
            )
            .map((candidate) => candidate.id),
      );
    }
    await _storageService.setStringList(
      pekerjaDismissedNotificationIdsKey,
      dismissed.toList(),
    );

    final dbIds = notifications.map((n) => n.dbId).whereType<int>().toList();
    if (dbIds.isNotEmpty) {
      try {
        await _notificationService.deleteNotifications(dbIds);
      } catch (_) {}
    }

    ref.invalidate(pekerjaNotificationsProvider);
  }

  void _showStatusPopup(String message) {
    if (!mounted) return;
    AppDialogs.showStatusDialog(
      context,
      isSuccess: true,
      title: 'Berhasil',
      message: message,
    );
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(pekerjaNotificationBadgeProvider.notifier).state = false;
    });

    final notificationsAsync = ref.watch(pekerjaNotificationsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leadingWidth: 0,
        leading: const SizedBox.shrink(),
        titleSpacing: 16,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                showPekerjaProfileBottomSheet(context, ref, null);
              },
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Padding(
                  padding: EdgeInsets.all(1),
                  child: ClipOval(
                    child: Image(
                      image: AssetImage('assets/images/image-profile.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Notifikasi',
              style: AppTextStyles.heading1.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        actions: [
          // Popup menu for notification management
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: Colors.grey[600], size: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            offset: const Offset(0, 48),
            onSelected: (value) {
              switch (value) {
                case 'read_all':
                  _markAllAsRead();
                  break;
                case 'delete_all':
                  _deleteAllNotifications();
                  break;
              }
            },
            itemBuilder:
                (context) => [
                  PopupMenuItem<String>(
                    value: 'read_all',
                    child: Row(
                      children: [
                        Icon(
                          Icons.done_all_rounded,
                          color: Colors.green[600],
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        const Text('Baca Semua'),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete_all',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_sweep_rounded,
                          color: Colors.red[600],
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        const Text('Hapus Semua'),
                      ],
                    ),
                  ),
                ],
          ),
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
                for (final category in _categories)
                  if (notifications
                      .where((notif) => notif.type == category.type)
                      .isNotEmpty) ...[
                    _buildSectionLabel(category.label),
                    const SizedBox(height: 10),
                    ...notifications
                        .where((notif) => notif.type == category.type)
                        .map(
                          (notif) => Dismissible(
                            key: ValueKey(notif.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: Colors.red[500],
                                borderRadius: BorderRadius.circular(14),
                              ),
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.delete_rounded,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Hapus',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            confirmDismiss: (_) async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder:
                                    (ctx) => AlertDialog(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      title: const Text('Hapus Notifikasi'),
                                      content: const Text(
                                        'Apakah Anda yakin ingin menghapus notifikasi ini?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed:
                                              () => Navigator.pop(ctx, false),
                                          child: Text(
                                            'Batal',
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ),
                                        ElevatedButton(
                                          onPressed:
                                              () => Navigator.pop(ctx, true),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red[600],
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                          child: const Text('Hapus'),
                                        ),
                                      ],
                                    ),
                              );
                              if (confirmed == true) {
                                await _dismissNotifications([notif]);
                                _showStatusPopup('Notifikasi dihapus');
                              }
                              return false;
                            },
                            child: NotificationItemCard(
                              notification: notif,
                              onAction: () async {
                                await _markAsRead(notif);
                                if (!context.mounted) return;
                                _handleNotificationAction(context, ref, notif);
                              },
                            ),
                          ),
                        ),
                    const SizedBox(height: 14),
                  ],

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
                        'Tidak ada notifikasi lagi',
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
        loading:
            () => const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
        error:
            (error, _) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: AppColors.error),
                  const SizedBox(height: 12),
                  Text(
                    'Gagal memuat notifikasi',
                    style: AppTextStyles.heading2.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed:
                        () => ref.invalidate(pekerjaNotificationsProvider),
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

  Widget _buildSectionLabel(String label) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: AppTextStyles.labelSemiBold.copyWith(
            fontSize: 12,
            color: AppColors.textSecondary,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }
}
