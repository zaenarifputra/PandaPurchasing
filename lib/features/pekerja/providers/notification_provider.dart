import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/services/app_notification_service.dart';
import '../models/notification_model.dart';

/// Provider: semua notifikasi pekerja — diambil dari database (app_notifications).
final pekerjaNotificationsProvider =
    FutureProvider<List<PekerjaNotification>>((ref) async {
  final rows = await AppNotificationService().getNotifications();

  return rows.map((row) {
    final type = _mapType(row['type']?.toString());
    final createdAt =
        DateTime.tryParse(row['created_at']?.toString() ?? '') ??
            DateTime.now();

    return PekerjaNotification(
      id: row['id'].toString(),
      title: row['title']?.toString() ?? 'Notifikasi',
      description: row['message']?.toString() ?? '',
      timeAgo: _formatTimeAgo(createdAt),
      type: type,
      actionLabel: _actionLabelForType(type),
      actionStyle: _actionStyleForType(type),
    );
  }).toList();
});

NotificationType _mapType(String? type) {
  switch (type) {
    case 'stok_kritis':
    case 'restock':
      return NotificationType.restock;
    case 'transaksi':
      return NotificationType.order;
    case 'produk':
      return NotificationType.schedule;
    default:
      return NotificationType.shift;
  }
}

String? _actionLabelForType(NotificationType type) {
  switch (type) {
    case NotificationType.restock:
      return 'Lihat Stok';
    case NotificationType.order:
      return 'Lihat Detail';
    case NotificationType.shift:
      return null;
    case NotificationType.schedule:
      return null;
  }
}

ActionStyle? _actionStyleForType(NotificationType type) {
  switch (type) {
    case NotificationType.restock:
      return ActionStyle.solidRed;
    case NotificationType.order:
      return ActionStyle.outlineRed;
    case NotificationType.shift:
      return null;
    case NotificationType.schedule:
      return null;
  }
}

String _formatTimeAgo(DateTime dt) {
  final diff = DateTime.now().difference(dt);
  if (diff.inMinutes < 1) return 'Baru saja';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays == 1) return 'Kemarin';
  return '${diff.inDays}d ago';
}
