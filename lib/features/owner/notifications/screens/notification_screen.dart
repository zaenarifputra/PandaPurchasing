import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../data/services/app_notification_service.dart';
import '../../../../data/services/storage_service.dart';
import '../../../../models/stock_model.dart';
import '../../../../models/transaction_model.dart';
import '../../../../providers/stock_provider.dart';
import '../../../../providers/transaction_provider.dart';
import '../../widgets/owner_app_bar.dart';

/// Unified notification item generated from real data
class _NotifItem {
  final String id;
  final int? dbId;
  final String? sourceKey;
  final String title;
  final String description;
  final DateTime timestamp;
  final _NotifType type;

  _NotifItem({
    required this.id,
    this.dbId,
    this.sourceKey,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.type,
  });
}

enum _NotifType {
  stok,
  stokKritis,
  stokMenipis,
  transaksi,
  restock,
  stokRusak,
  produk,
}

const _dismissedNotificationIdsKey = 'owner_dismissed_notification_ids';
const _readNotificationIdsKey = 'owner_read_notification_ids';

/// Provider that generates notifications from real data
final _notificationsProvider = FutureProvider<List<_NotifItem>>((ref) async {
  final notifications = <_NotifItem>[];
  final appProductSourceIds = <String>{};
  final appRestockSourceIds = <String>{};
  final appRestockKeys = <String>{};
  final dismissedIds =
      (await StorageService().getStringList(
        _dismissedNotificationIdsKey,
      ))?.toSet() ??
      <String>{};

  // 0. App notification log for events created by owner actions.
  try {
    final rows = await AppNotificationService().getNotifications();
    for (final row in rows) {
      final dbId = row['id'] as int;
      final id = 'app-$dbId';
      final type = row['type']?.toString();
      final sourceTable = row['source_table']?.toString();
      final sourceId = row['source_id']?.toString();
      final sourceKey =
          type == 'stok'
              ? null
              : _notificationSourceKey(
                type: type,
                sourceTable: sourceTable,
                sourceId: sourceId,
              );
      if (dismissedIds.contains(id) ||
          (sourceKey != null && dismissedIds.contains(sourceKey))) {
        continue;
      }
      if (type == 'produk') {
        if (sourceId != null) appProductSourceIds.add(sourceId);
      }
      if (type == 'restock') {
        if (sourceId != null) appRestockSourceIds.add(sourceId);
        final key = _restockSignatureFromText(row['message']?.toString() ?? '');
        if (key != null) appRestockKeys.add(key);
      }

      notifications.add(
        _NotifItem(
          id: id,
          dbId: dbId,
          sourceKey: sourceKey,
          title: row['title']?.toString() ?? 'Notifikasi',
          description: row['message']?.toString() ?? '',
          timestamp:
              DateTime.tryParse(row['created_at']?.toString() ?? '') ??
              DateTime.now(),
          type: _mapNotifType(type),
        ),
      );
    }
  } catch (_) {}

  // 0b. Product CRUD fallback from produk table.
  try {
    final rows = await Supabase.instance.client
        .from('produk')
        .select('id, tipe, varian, harga, is_active, created_at, updated_at')
        .order('updated_at', ascending: false)
        .limit(20);
    final now = DateTime.now();

    for (final raw in rows) {
      final row = Map<String, dynamic>.from(raw);
      final productId = row['id']?.toString();
      if (productId == null || appProductSourceIds.contains(productId)) {
        continue;
      }

      final updatedAt =
          DateTime.tryParse(row['updated_at']?.toString() ?? '') ??
          DateTime.now();
      if (now.difference(updatedAt).inDays > 7) continue;

      final id = 'produk-$productId-${updatedAt.millisecondsSinceEpoch}';
      final sourceKey = _notificationSourceKey(
        type: 'produk',
        sourceTable: 'produk',
        sourceId: productId,
      );
      if (dismissedIds.contains(id) ||
          (sourceKey != null && dismissedIds.contains(sourceKey))) {
        continue;
      }

      final createdAt = DateTime.tryParse(row['created_at']?.toString() ?? '');
      final isActive = row['is_active'] as bool? ?? true;
      final productName = _formatProductName(row['varian']?.toString() ?? '');
      final title =
          !isActive
              ? 'Produk Dihapus'
              : createdAt != null &&
                  updatedAt.difference(createdAt).inSeconds.abs() <= 3
              ? 'Produk Ditambahkan'
              : 'Produk Diperbarui';
      final action =
          !isActive
              ? 'dihapus'
              : title == 'Produk Ditambahkan'
              ? 'ditambahkan'
              : 'diperbarui';

      notifications.add(
        _NotifItem(
          id: id,
          sourceKey: sourceKey,
          title: title,
          description: '$productName berhasil $action.',
          timestamp: updatedAt,
          type: _NotifType.produk,
        ),
      );
    }
  } catch (_) {}

  // 1. Stock reminder notifications
  try {
    final stockItems = await ref.watch(allStockItemsProvider.future);
    final stocksNeedingAttention =
        stockItems.where((stock) => stock.isCritical || stock.isLow).toList()
          ..sort((a, b) {
            if (a.isCritical && !b.isCritical) return -1;
            if (!a.isCritical && b.isCritical) return 1;
            return a.currentQuantity.compareTo(b.currentQuantity);
          });

    for (final stock in stocksNeedingAttention) {
      final isCritical = stock.isCritical;
      final id =
          isCritical
              ? 'stock-critical-${stock.id}-${stock.currentQuantity}'
              : 'stock-low-${stock.id}-${stock.currentQuantity}';
      final sourceKey =
          isCritical ? 'stock-critical:${stock.id}' : 'stock-low:${stock.id}';
      if (dismissedIds.contains(id) || dismissedIds.contains(sourceKey)) {
        continue;
      }
      notifications.add(
        _NotifItem(
          id: id,
          sourceKey: sourceKey,
          title:
              isCritical
                  ? 'Stok Kritis: ${stock.name}'
                  : 'Stok Menipis: ${stock.name}',
          description:
              isCritical
                  ? 'Stok ${stock.name} tinggal ${stock.currentQuantity} ${stock.unit.displayName}. Segera lakukan restock.'
                  : 'Stok ${stock.name} tersisa ${stock.currentQuantity} ${stock.unit.displayName}. Siapkan restock sebelum habis.',
          timestamp: DateTime.now(),
          type: isCritical ? _NotifType.stokKritis : _NotifType.stokMenipis,
        ),
      );
    }
  } catch (_) {}

  // 2. Today's transaction notifications
  try {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final allTransactions = await ref.watch(allTransactionsProvider.future);
    final todayTx =
        allTransactions
            .where(
              (tx) =>
                  tx.transactionDate.isAfter(startOfDay) &&
                  tx.transactionDate.isBefore(endOfDay) &&
                  tx.status == TransactionStatus.aktif,
            )
            .toList();

    for (final tx in todayTx.take(5)) {
      final id = 'tx-${tx.id}';
      final sourceKey = _notificationSourceKey(
        type: 'transaksi',
        sourceTable: 'transaksi',
        sourceId: tx.id,
      );
      if (dismissedIds.contains(id) ||
          (sourceKey != null && dismissedIds.contains(sourceKey))) {
        continue;
      }
      notifications.add(
        _NotifItem(
          id: id,
          sourceKey: sourceKey,
          title: 'Transaksi Baru ${tx.transactionNumber}',
          description:
              '${tx.cashierName} mencatat transaksi senilai Rp ${NumberFormat('#,###', 'id_ID').format(tx.totalAmount)}',
          timestamp: tx.transactionDate,
          type: _NotifType.transaksi,
        ),
      );
    }
  } catch (_) {}

  // 3. Recent restock notifications
  try {
    final restockHistory = await ref.watch(restockHistoryProvider.future);
    final now = DateTime.now();
    final recentRestocks =
        restockHistory
            .where((r) => now.difference(r.restockDate).inDays <= 1)
            .toList();

    for (final restock in recentRestocks.take(5)) {
      // Skip if already covered by app_notifications
      if (appRestockSourceIds.contains(restock.stockItemId)) continue;
      if (appRestockKeys.contains(
        _restockSignature(
          restock.stockItemName,
          restock.quantity,
          restock.unit.displayName,
        ),
      )) {
        continue;
      }
      appRestockKeys.add(
        _restockSignature(
          restock.stockItemName,
          restock.quantity,
          restock.unit.displayName,
        ),
      );
      final id = 'restock-${restock.id}';
      final sourceKey = _notificationSourceKey(
        type: 'restock',
        sourceTable: 'restock_log',
        sourceId: restock.id,
      );
      if (dismissedIds.contains(id) ||
          (sourceKey != null && dismissedIds.contains(sourceKey))) {
        continue;
      }
      notifications.add(
        _NotifItem(
          id: id,
          sourceKey: sourceKey,
          title: 'Restock Berhasil',
          description:
              '${restock.stockItemName} +${restock.quantity} ${restock.unit.displayName} dicatat oleh ${restock.recordedByName}.',
          timestamp: restock.restockDate,
          type: _NotifType.restock,
        ),
      );
    }
  } catch (_) {}

  // 4. Recent damaged stock notifications
  try {
    final damagedReports = await ref.watch(damagedStockReportsProvider.future);
    final now = DateTime.now();
    final recentDamaged =
        damagedReports
            .where((report) => now.difference(report.reportDate).inDays <= 7)
            .toList();

    for (final report in recentDamaged.take(10)) {
      final id = 'damaged-${report.id}';
      final sourceKey = _notificationSourceKey(
        type: 'stok_rusak',
        sourceTable: 'stok_rusak',
        sourceId: report.id,
      );
      if (dismissedIds.contains(id) ||
          (sourceKey != null && dismissedIds.contains(sourceKey))) {
        continue;
      }
      notifications.add(
        _NotifItem(
          id: id,
          sourceKey: sourceKey,
          title: 'Stok Rusak Dicatat',
          description:
              '${report.stockItemName} -${report.quantity} ${report.unit.displayName} (${_damageLabel(report.category)}).',
          timestamp: report.reportDate,
          type: _NotifType.stokRusak,
        ),
      );
    }
  } catch (_) {}

  final visibleNotifications =
      notifications
          .where(
            (notification) =>
                !_dismissalKeysForNotification(
                  notification,
                ).any(dismissedIds.contains),
          )
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

  final seen = <String>{};
  return [
    for (final notification in visibleNotifications)
      if (seen.add(_notificationDedupeKey(notification))) notification,
  ];
});

_NotifType _mapNotifType(String? type) {
  switch (type) {
    case 'stok':
      return _NotifType.stok;
    case 'transaksi':
      return _NotifType.transaksi;
    case 'restock':
      return _NotifType.restock;
    case 'stok_rusak':
      return _NotifType.stokRusak;
    case 'produk':
      return _NotifType.produk;
    case 'stok_menipis':
      return _NotifType.stokMenipis;
    case 'stok_kritis':
    default:
      return _NotifType.stokKritis;
  }
}

String? _notificationSourceKey({
  required String? type,
  required String? sourceTable,
  required Object? sourceId,
}) {
  final normalizedType = type?.trim();
  final normalizedTable = sourceTable?.trim();
  final normalizedId = sourceId?.toString().trim();
  if (normalizedType == null ||
      normalizedType.isEmpty ||
      normalizedTable == null ||
      normalizedTable.isEmpty ||
      normalizedId == null ||
      normalizedId.isEmpty) {
    return null;
  }
  return 'source:$normalizedType:$normalizedTable:$normalizedId';
}

String _damageLabel(DamageCategory category) {
  switch (category) {
    case DamageCategory.kadaluarsa:
      return 'kadaluarsa';
    case DamageCategory.pecah:
      return 'pecah';
    case DamageCategory.rusak:
      return 'rusak';
    case DamageCategory.tumpah:
      return 'tumpah';
    case DamageCategory.lainnya:
      return 'lainnya';
  }
}

String _formatProductName(String varian) {
  switch (varian) {
    case 'ayam_ori':
      return 'Ayam Original';
    case 'ayam_udang':
      return 'Ayam Udang';
    case 'smokebeef':
      return 'Smokebeef';
    case 'keju':
      return 'Keju';
    case 'nori':
      return 'Nori';
    case 'lumpia':
      return 'Lumpia';
    case 'mix':
      return 'Mix';
    default:
      return varian
          .replaceAll('_', ' ')
          .split(' ')
          .where((word) => word.isNotEmpty)
          .map((word) => word[0].toUpperCase() + word.substring(1))
          .join(' ');
  }
}

String _notificationDedupeKey(_NotifItem item) {
  if (item.type == _NotifType.stok) {
    return item.id;
  }

  if (item.type == _NotifType.restock) {
    return _restockSignatureFromText('${item.title} ${item.description}') ??
        _normalizeText('${item.type.name}:${item.title}:${item.description}');
  }

  return _normalizeText('${item.type.name}:${item.title}:${item.description}');
}

Set<String> _dismissalKeysForNotification(_NotifItem item) {
  return {
    item.id,
    _notificationDedupeKey(item),
    if (item.sourceKey != null) item.sourceKey!,
  };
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

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  static const Color _primaryRed = Color(0xFFB71C1C);
  static const Color _textPrimary = Color(0xFF201A1A);
  static const Color _textSecondary = Color(0xFF534341);

  final Set<String> _readIds = {};
  final Set<String> _selectedIds = {};
  RealtimeChannel? _notificationChannel;
  bool _selectionMode = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(ownerNotificationBadgeProvider.notifier).clear();
      }
    });
    _loadReadIds();
    _listenForNotificationChanges();
  }

  @override
  void dispose() {
    _notificationChannel?.unsubscribe();
    super.dispose();
  }

  Future<void> _loadReadIds() async {
    final ids = await StorageService().getStringList(_readNotificationIdsKey);
    if (!mounted || ids == null) return;
    setState(() => _readIds.addAll(ids));
  }

  Future<void> _persistReadIds() async {
    await StorageService().setStringList(
      _readNotificationIdsKey,
      _readIds.toList(),
    );
  }

  void _listenForNotificationChanges() {
    _notificationChannel =
        Supabase.instance.client
            .channel('owner_notification_screen_${identityHashCode(this)}')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'app_notifications',
              callback: (_) => _refreshNotifications(),
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'produk',
              callback: (_) => _refreshNotifications(),
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'product_categories',
              callback: (_) => _refreshNotifications(),
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'restock_log',
              callback: (_) => _refreshNotifications(),
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'stok_bahan',
              callback: (_) => _refreshNotifications(),
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'transaksi',
              callback: (_) => _refreshNotifications(),
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.insert,
              schema: 'public',
              table: 'stok_rusak',
              callback: (_) => _refreshNotifications(),
            )
            .subscribe();
  }

  void _refreshNotifications() {
    if (!mounted) return;
    ref.invalidate(_notificationsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final notifsAsync = ref.watch(_notificationsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F2),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        leading: IconButton(
          icon: Icon(
            _selectionMode ? Icons.close : Icons.arrow_back,
            color: _primaryRed,
          ),
          onPressed:
              _selectionMode
                  ? () => setState(() {
                    _selectionMode = false;
                    _selectedIds.clear();
                  })
                  : () => context.pop(),
        ),
        title: Text(
          'Notifikasi',
          style: GoogleFonts.lexend(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: _primaryRed,
          ),
        ),
        actions: [
          notifsAsync.maybeWhen(
            data:
                (notifications) =>
                    notifications.isEmpty
                        ? const SizedBox.shrink()
                        : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!_selectionMode)
                              IconButton(
                                tooltip: 'Baca semua',
                                onPressed: () => _markAllRead(notifications),
                                icon: const Icon(
                                  Icons.done_all_rounded,
                                  color: _primaryRed,
                                ),
                              ),
                            TextButton(
                              onPressed:
                                  () => _toggleSelectionMode(notifications),
                              child: Text(
                                _selectionMode ? 'Semua' : 'Pilih',
                                style: GoogleFonts.lexend(
                                  color: _primaryRed,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
            orElse: () => const SizedBox.shrink(),
          ),
          if (_selectionMode)
            IconButton(
              onPressed:
                  _selectedIds.isEmpty
                      ? null
                      : () => _deleteSelected(
                        notifsAsync.asData?.value ?? const [],
                      ),
              icon: const Icon(Icons.delete_outline, color: _primaryRed),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(_notificationsProvider);
          ref.invalidate(criticalStockItemsProvider);
          ref.invalidate(allStockItemsProvider);
          ref.invalidate(allTransactionsProvider);
          ref.invalidate(restockHistoryProvider);
          ref.invalidate(damagedStockReportsProvider);
        },
        color: _primaryRed,
        child: notifsAsync.when(
          data: (notifications) {
            if (notifications.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      size: 56.sp,
                      color: Colors.grey[300],
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'Belum ada notifikasi',
                      style: GoogleFonts.lexend(
                        fontSize: 14.sp,
                        color: Colors.grey[400],
                      ),
                    ),
                  ],
                ),
              );
            }

            final categories = <({String label, _NotifType type})>[
              (label: 'TRANSAKSI', type: _NotifType.transaksi),
              (label: 'PRODUK', type: _NotifType.produk),
              (label: 'STOK', type: _NotifType.stok),
              (label: 'RESTOCK', type: _NotifType.restock),
              (label: 'STOK RUSAK', type: _NotifType.stokRusak),
              (label: 'STOK KRITIS', type: _NotifType.stokKritis),
              (label: 'STOK MENIPIS', type: _NotifType.stokMenipis),
            ];

            return ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              children: [
                for (final category in categories)
                  if (notifications
                      .where(
                        (notification) => notification.type == category.type,
                      )
                      .isNotEmpty) ...[
                    _buildSectionLabel(category.label),
                    ...notifications
                        .where(
                          (notification) => notification.type == category.type,
                        )
                        .map((notification) => _buildNotifCard(notification)),
                    SizedBox(height: 8.h),
                  ],
                SizedBox(height: 32.h),
              ],
            );
          },
          loading:
              () => const Center(
                child: CircularProgressIndicator(color: _primaryRed),
              ),
          error:
              (error, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 48.sp,
                      color: Colors.red[300],
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'Gagal memuat notifikasi',
                      style: GoogleFonts.lexend(
                        fontSize: 14.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                    TextButton(
                      onPressed: () => ref.invalidate(_notificationsProvider),
                      child: Text(
                        'Coba Lagi',
                        style: GoogleFonts.lexend(
                          color: _primaryRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Text(
        label,
        style: GoogleFonts.lexend(
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          color: Colors.grey[500],
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildNotifCard(_NotifItem notif) {
    final isRead = _readIds.contains(notif.id);
    final isSelected = _selectedIds.contains(notif.id);

    IconData icon;
    Color bgColor;
    switch (notif.type) {
      case _NotifType.stok:
        icon = Icons.inventory_2_outlined;
        bgColor = const Color(0xFF0F766E);
        break;
      case _NotifType.stokKritis:
        icon = Icons.inventory_2_outlined;
        bgColor = const Color(0xFFB71C1C);
        break;
      case _NotifType.stokMenipis:
        icon = Icons.inventory_2_outlined;
        bgColor = const Color(0xFFF57C00);
        break;
      case _NotifType.transaksi:
        icon = Icons.receipt_long_outlined;
        bgColor = const Color(0xFF1565C0);
        break;
      case _NotifType.restock:
        icon = Icons.add_shopping_cart_outlined;
        bgColor = const Color(0xFF2E7D32);
        break;
      case _NotifType.stokRusak:
        icon = Icons.warning_amber_rounded;
        bgColor = const Color(0xFFC62828);
        break;
      case _NotifType.produk:
        icon = Icons.inventory_2_outlined;
        bgColor = const Color(0xFF6A1B9A);
        break;
    }

    final timeStr = _formatTime(notif.timestamp);

    return GestureDetector(
      onTap: () {
        if (_selectionMode) {
          setState(() {
            if (isSelected) {
              _selectedIds.remove(notif.id);
            } else {
              _selectedIds.add(notif.id);
            }
          });
          return;
        }
        setState(() => _readIds.add(notif.id));
        _persistReadIds();
        _showNotificationDetail(notif);
      },
      onLongPress: () {
        setState(() {
          _selectionMode = true;
          _selectedIds.add(notif.id);
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: isRead ? Colors.white : const Color(0xFFFFF7F9),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isRead ? Colors.grey[200]! : const Color(0xFFFFCDD2),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon circle
            if (_selectionMode)
              Padding(
                padding: EdgeInsets.only(top: 8.h),
                child: Checkbox(
                  value: isSelected,
                  onChanged: (_) {
                    setState(() {
                      if (isSelected) {
                        _selectedIds.remove(notif.id);
                      } else {
                        _selectedIds.add(notif.id);
                      }
                    });
                  },
                  activeColor: _primaryRed,
                  visualDensity: VisualDensity.compact,
                ),
              )
            else
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 20.sp),
              ),
            SizedBox(width: 12.w),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notif.title,
                          style: GoogleFonts.lexend(
                            fontSize: 13.sp,
                            fontWeight:
                                isRead ? FontWeight.w500 : FontWeight.w700,
                            color: _textPrimary,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        timeStr,
                        style: GoogleFonts.lexend(
                          fontSize: 11.sp,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    notif.description,
                    style: GoogleFonts.lexend(
                      fontSize: 12.sp,
                      color: _textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            // Unread indicator
            if (!isRead) ...[
              SizedBox(width: 8.w),
              Container(
                width: 8.w,
                height: 8.w,
                margin: EdgeInsets.only(top: 4.h),
                decoration: const BoxDecoration(
                  color: Color(0xFFB71C1C),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showNotificationDetail(_NotifItem notif) {
    final timeStr = DateFormat(
      'dd MMM yyyy, HH:mm',
      'id_ID',
    ).format(notif.timestamp.toLocal());

    return showDialog(
      context: context,
      barrierDismissible: true,
      builder:
          (dialogContext) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42.w,
                        height: 42.w,
                        decoration: BoxDecoration(
                          color: _notifTypeColor(notif.type),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _notifTypeIcon(notif.type),
                          color: Colors.white,
                          size: 21.sp,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          notif.title,
                          style: GoogleFonts.lexend(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w800,
                            color: _textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    _notifTypeLabel(notif.type),
                    style: GoogleFonts.lexend(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: _primaryRed,
                      letterSpacing: 0.7,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    notif.description,
                    style: GoogleFonts.lexend(
                      fontSize: 13.sp,
                      color: _textSecondary,
                      height: 1.45,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    timeStr,
                    style: GoogleFonts.lexend(
                      fontSize: 11.sp,
                      color: Colors.grey[500],
                    ),
                  ),
                  SizedBox(height: 20.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryRed,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(vertical: 13.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        'Tutup',
                        style: GoogleFonts.lexend(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  IconData _notifTypeIcon(_NotifType type) {
    switch (type) {
      case _NotifType.stok:
        return Icons.inventory_2_outlined;
      case _NotifType.stokKritis:
        return Icons.inventory_2_outlined;
      case _NotifType.stokMenipis:
        return Icons.inventory_2_outlined;
      case _NotifType.transaksi:
        return Icons.receipt_long_outlined;
      case _NotifType.restock:
        return Icons.add_shopping_cart_outlined;
      case _NotifType.stokRusak:
        return Icons.warning_amber_rounded;
      case _NotifType.produk:
        return Icons.inventory_2_outlined;
    }
  }

  Color _notifTypeColor(_NotifType type) {
    switch (type) {
      case _NotifType.stok:
        return const Color(0xFF0F766E);
      case _NotifType.stokKritis:
        return const Color(0xFFB71C1C);
      case _NotifType.stokMenipis:
        return const Color(0xFFF57C00);
      case _NotifType.transaksi:
        return const Color(0xFF1565C0);
      case _NotifType.restock:
        return const Color(0xFF2E7D32);
      case _NotifType.stokRusak:
        return const Color(0xFFC62828);
      case _NotifType.produk:
        return const Color(0xFF6A1B9A);
    }
  }

  String _notifTypeLabel(_NotifType type) {
    switch (type) {
      case _NotifType.stok:
        return 'STOK';
      case _NotifType.stokKritis:
        return 'STOK KRITIS';
      case _NotifType.stokMenipis:
        return 'STOK MENIPIS';
      case _NotifType.transaksi:
        return 'TRANSAKSI';
      case _NotifType.restock:
        return 'RESTOCK';
      case _NotifType.stokRusak:
        return 'STOK RUSAK';
      case _NotifType.produk:
        return 'PRODUK';
    }
  }

  void _toggleSelectionMode(List<_NotifItem> notifications) {
    setState(() {
      if (!_selectionMode) {
        _selectionMode = true;
        _selectedIds.clear();
        return;
      }

      if (_selectedIds.length == notifications.length) {
        _selectedIds.clear();
      } else {
        _selectedIds
          ..clear()
          ..addAll(notifications.map((notification) => notification.id));
      }
    });
  }

  Future<void> _markAllRead(List<_NotifItem> notifications) async {
    setState(() {
      _readIds.addAll(notifications.map((notification) => notification.id));
    });
    _persistReadIds();
    try {
      await AppNotificationService().markAllAsRead();
    } catch (_) {}
    ref.read(ownerNotificationBadgeProvider.notifier).clear();
  }

  Future<void> _deleteSelected(List<_NotifItem> notifications) async {
    final selected =
        notifications
            .where((notification) => _selectedIds.contains(notification.id))
            .toList();
    if (selected.isEmpty) return;

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder:
          (dialogContext) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFEBEE),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      color: _primaryRed,
                      size: 40.sp,
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Title
                  Text(
                    'Hapus Notifikasi?',
                    style: GoogleFonts.lexend(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: _textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8.h),

                  // Description
                  Text(
                    'Yakin ingin menghapus ${selected.length} notifikasi? Notifikasi yang dihapus tidak bisa dikembalikan.',
                    style: GoogleFonts.lexend(
                      fontSize: 13.sp,
                      color: _textSecondary,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 24.h),

                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(dialogContext, false),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            side: BorderSide(
                              color: Colors.grey[300]!,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: Text(
                            'Batal',
                            style: GoogleFonts.lexend(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                              color: _textSecondary,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(dialogContext, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryRed,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: Text(
                            'Hapus',
                            style: GoogleFonts.lexend(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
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
    );

    if (confirmed != true) return;

    // Optimistic UI: immediately clear selection and exit selection mode
    final keysToDismiss =
        selected.expand(_dismissalKeysForNotification).toSet();
    setState(() {
      _selectionMode = false;
      _selectedIds.clear();
    });

    // Delete from DB (app_notifications table)
    final dbIds =
        selected
            .map((notification) => notification.dbId)
            .whereType<int>()
            .toList();
    if (dbIds.isNotEmpty) {
      try {
        await AppNotificationService().deleteNotifications(dbIds);
      } catch (_) {}
    }

    // Persist dismissed IDs to local storage BEFORE invalidating provider
    final storage = StorageService();
    final dismissed =
        (await storage.getStringList(_dismissedNotificationIdsKey))?.toSet() ??
        <String>{};
    dismissed.addAll(keysToDismiss);
    for (final notification in selected) {
      for (final candidate in notifications.where(
        (candidate) =>
            _notificationDedupeKey(candidate) ==
            _notificationDedupeKey(notification),
      )) {
        dismissed.addAll(_dismissalKeysForNotification(candidate));
      }
    }
    await storage.setStringList(
      _dismissedNotificationIdsKey,
      dismissed.toList(),
    );

    // Now invalidate — the provider will re-fetch and filter out dismissed IDs
    if (!mounted) return;
    ref.invalidate(_notificationsProvider);
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} menit lalu';
    } else if (diff.inHours < 24) {
      return DateFormat('HH:mm').format(dt);
    } else if (diff.inDays == 1) {
      return 'Kemarin';
    }
    return DateFormat('dd MMM').format(dt);
  }
}
