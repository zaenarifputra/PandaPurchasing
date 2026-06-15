import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../data/services/app_notification_service.dart';
import '../../../data/services/storage_service.dart';
import '../../../models/transaction_model.dart';
import '../../../providers/transaction_provider.dart' as global;
import '../models/notification_model.dart';

const pekerjaDismissedNotificationIdsKey = 'pekerja_dismissed_notification_ids';
const pekerjaReadNotificationIdsKey = 'pekerja_read_notification_ids';

/// Provider: semua notifikasi pekerja — diambil dari database (app_notifications).
final pekerjaNotificationsProvider = FutureProvider<List<PekerjaNotification>>((
  ref,
) async {
  final notifications = <PekerjaNotification>[];
  final seen = <String>{};
  final storage = StorageService();
  final dismissedIds =
      (await storage.getStringList(
        pekerjaDismissedNotificationIdsKey,
      ))?.toSet() ??
      <String>{};
  final readIds =
      (await storage.getStringList(pekerjaReadNotificationIdsKey))?.toSet() ??
      <String>{};

  void addNotification(PekerjaNotification notification) {
    if (dismissedIds.contains(notification.id)) return;
    final key = _dedupeKey(notification);
    if (seen.add(key)) {
      notifications.add(notification);
    }
  }

  try {
    final rows = await AppNotificationService().getNotifications();
    for (final row in rows) {
      final type = _mapType(row['type']?.toString());
      final createdAt =
          DateTime.tryParse(row['created_at']?.toString() ?? '') ??
          DateTime.now();
      final sourceTable = row['source_table']?.toString();
      final sourceId = row['source_id']?.toString();
      final notificationId =
          row['type']?.toString() == 'transaksi' &&
                  sourceTable == 'transaksi' &&
                  sourceId != null &&
                  sourceId.isNotEmpty
              ? 'tx-$sourceId'
              : 'app-${row['id']}';

      addNotification(
        PekerjaNotification(
          id: notificationId,
          dbId: row['id'] as int?,
          title: row['title']?.toString() ?? 'Notifikasi',
          description: row['message']?.toString() ?? '',
          createdAt: createdAt,
          timeAgo: _formatTimeAgo(createdAt),
          type: type,
          actionLabel: _actionLabelForType(type),
          actionStyle: _actionStyleForType(type),
          isRead: readIds.contains(notificationId),
        ),
      );
    }
  } catch (_) {}

  try {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final startOfTomorrow = DateTime(now.year, now.month, now.day + 1);
    final transactions = await ref.watch(global.allTransactionsProvider.future);
    final todayTransactions =
        transactions
            .where(
              (tx) =>
                  tx.status == TransactionStatus.aktif &&
                  !tx.transactionDate.isBefore(startOfDay) &&
                  tx.transactionDate.isBefore(startOfTomorrow),
            )
            .toList()
          ..sort((a, b) => b.transactionDate.compareTo(a.transactionDate));

    for (final tx in todayTransactions.take(20)) {
      addNotification(
        PekerjaNotification(
          id: 'tx-${tx.id}',
          title: 'Transaksi Baru ${tx.transactionNumber}',
          description:
              '${tx.cashierName} mencatat transaksi senilai Rp ${NumberFormat('#,###', 'id_ID').format(tx.totalAmount)}.',
          createdAt: tx.transactionDate,
          timeAgo: _formatTimeAgo(tx.transactionDate),
          type: NotificationType.order,
          actionLabel: _actionLabelForType(NotificationType.order),
          actionStyle: _actionStyleForType(NotificationType.order),
          isRead: readIds.contains('tx-${tx.id}'),
        ),
      );
    }
  } catch (_) {}

  notifications.sort(
    (a, b) => (b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(
      a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0),
    ),
  );
  return notifications;
});

NotificationType _mapType(String? type) {
  switch (type) {
    case 'stok_kritis':
    case 'stok_menipis':
    case 'stok':
    case 'restock':
    case 'stok_rusak':
      return NotificationType.restock;
    case 'transaksi':
      return NotificationType.order;
    case 'produk':
      return NotificationType.schedule;
    default:
      return NotificationType.shift;
  }
}

String _dedupeKey(PekerjaNotification notification) {
  if (notification.type == NotificationType.restock) {
    return _restockSignatureFromText(
          '${notification.title} ${notification.description}',
        ) ??
        _normalizeText(
          '${notification.type.name}:${notification.title}:${notification.description}',
        );
  }

  return _normalizeText(
    '${notification.type.name}:${notification.title}:${notification.description}',
  );
}

String _normalizeText(String value) {
  return value
      .toLowerCase()
      .replaceAll(RegExp(r'[^\w\s+]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

String _restockSignature(String name, int quantity, String unit) {
  return 'restock:${_normalizeText(name)}:$quantity:${_normalizeText(unit)}';
}

String? _restockSignatureFromText(String value) {
  final normalized = _normalizeText(value);
  final patterns = [
    RegExp(r'(?:^|restock berhasil )(.+?) ditambah \+?(\d+) ([a-z0-9_]+)'),
    RegExp(r'(?:^|restock berhasil )(.+?) \+?(\d+) ([a-z0-9_]+) dicatat'),
  ];

  for (final pattern in patterns) {
    final match = pattern.firstMatch(normalized);
    if (match == null) continue;
    final name = match.group(1);
    final quantity = int.tryParse(match.group(2) ?? '');
    final unit = match.group(3);
    if (name == null || quantity == null || unit == null) continue;
    return _restockSignature(name, quantity, unit);
  }

  return null;
}

String pekerjaNotificationDedupeKey(PekerjaNotification notification) {
  return _dedupeKey(notification);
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
