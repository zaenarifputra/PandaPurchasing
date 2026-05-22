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
  final String title;
  final String description;
  final DateTime timestamp;
  final _NotifType type;

  _NotifItem({
    required this.id,
    this.dbId,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.type,
  });
}

enum _NotifType { stokKritis, transaksi, restock, stokRusak, produk }

const _dismissedNotificationIdsKey = 'owner_dismissed_notification_ids';
const _readNotificationIdsKey = 'owner_read_notification_ids';

/// Provider that generates notifications from real data
final _notificationsProvider = FutureProvider<List<_NotifItem>>((ref) async {
  final notifications = <_NotifItem>[];
  final appProductSourceIds = <String>{};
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
      if (dismissedIds.contains(id)) continue;
      if (row['type']?.toString() == 'produk') {
        final sourceId = row['source_id']?.toString();
        if (sourceId != null) appProductSourceIds.add(sourceId);
      }

      notifications.add(
        _NotifItem(
          id: id,
          dbId: dbId,
          title: row['title']?.toString() ?? 'Notifikasi',
          description: row['message']?.toString() ?? '',
          timestamp:
              DateTime.tryParse(row['created_at']?.toString() ?? '') ??
              DateTime.now(),
          type: _mapNotifType(row['type']?.toString()),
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
      if (dismissedIds.contains(id)) continue;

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
          title: title,
          description: '$productName berhasil $action.',
          timestamp: updatedAt,
          type: _NotifType.produk,
        ),
      );
    }
  } catch (_) {}

  // 1. Critical stock notifications
  try {
    final criticalStocks = await ref.watch(criticalStockItemsProvider.future);
    for (final stock in criticalStocks) {
      final id = 'stock-${stock.id}';
      if (dismissedIds.contains(id)) continue;
      notifications.add(
        _NotifItem(
          id: id,
          title: 'Stok Kritis: ${stock.name}',
          description:
              'Stok ${stock.name} tinggal ${stock.currentQuantity} ${stock.unit.displayName}. Segera lakukan restock.',
          timestamp: DateTime.now(),
          type: _NotifType.stokKritis,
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
      if (dismissedIds.contains(id)) continue;
      notifications.add(
        _NotifItem(
          id: id,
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
      final id = 'restock-${restock.id}';
      if (dismissedIds.contains(id)) continue;
      notifications.add(
        _NotifItem(
          id: id,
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
      if (dismissedIds.contains(id)) continue;
      notifications.add(
        _NotifItem(
          id: id,
          title: 'Stok Rusak Dicatat',
          description:
              '${report.stockItemName} -${report.quantity} ${report.unit.displayName} (${_damageLabel(report.category)}).',
          timestamp: report.reportDate,
          type: _NotifType.stokRusak,
        ),
      );
    }
  } catch (_) {}

  // Sort by timestamp descending
  notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));

  return notifications;
});

_NotifType _mapNotifType(String? type) {
  switch (type) {
    case 'transaksi':
      return _NotifType.transaksi;
    case 'restock':
      return _NotifType.restock;
    case 'stok_rusak':
      return _NotifType.stokRusak;
    case 'produk':
      return _NotifType.produk;
    case 'stok_kritis':
    default:
      return _NotifType.stokKritis;
  }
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

            // Group by today / older
            final now = DateTime.now();
            final startOfToday = DateTime(now.year, now.month, now.day);
            final todayNotifs =
                notifications
                    .where((n) => n.timestamp.isAfter(startOfToday))
                    .toList();
            final olderNotifs =
                notifications
                    .where((n) => n.timestamp.isBefore(startOfToday))
                    .toList();

            return ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              children: [
                if (todayNotifs.isNotEmpty) ...[
                  _buildSectionLabel('HARI INI'),
                  ...todayNotifs.map((n) => _buildNotifCard(n)),
                  SizedBox(height: 8.h),
                ],
                if (olderNotifs.isNotEmpty) ...[
                  _buildSectionLabel('SEBELUMNYA'),
                  ...olderNotifs.map((n) => _buildNotifCard(n)),
                  SizedBox(height: 20.h),
                ],
                // End hint
                Center(
                  child: Column(
                    children: [
                      SizedBox(height: 32.h),
                      Icon(
                        Icons.notifications_none_rounded,
                        size: 40.sp,
                        color: Colors.grey[300],
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Tidak ada notifikasi lagi',
                        style: GoogleFonts.lexend(
                          fontSize: 12.sp,
                          color: Colors.grey[400],
                        ),
                      ),
                      SizedBox(height: 32.h),
                    ],
                  ),
                ),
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
      case _NotifType.stokKritis:
        icon = Icons.inventory_2_outlined;
        bgColor = const Color(0xFFB71C1C);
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

        // Navigate to the relevant screen based on notification type
        switch (notif.type) {
          case _NotifType.stokKritis:
          case _NotifType.restock:
            context.push('/dashboard/owner/restock');
            break;
          case _NotifType.transaksi:
            context.push('/dashboard/owner/transaction');
            break;
          case _NotifType.stokRusak:
            context.push('/dashboard/owner/stok-rusak');
            break;
          case _NotifType.produk:
            context.push('/dashboard/owner/manajemen-produk');
            break;
        }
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

  void _markAllRead(List<_NotifItem> notifications) {
    setState(() {
      _readIds.addAll(notifications.map((notification) => notification.id));
    });
    _persistReadIds();
    ref.read(ownerNotificationBadgeProvider.notifier).clear();
  }

  Future<void> _deleteSelected(List<_NotifItem> notifications) async {
    final selected =
        notifications
            .where((notification) => _selectedIds.contains(notification.id))
            .toList();
    if (selected.isEmpty) return;

    final dbIds =
        selected
            .map((notification) => notification.dbId)
            .whereType<int>()
            .toList();
    if (dbIds.isNotEmpty) {
      await AppNotificationService().deleteNotifications(dbIds);
    }

    final storage = StorageService();
    final dismissed =
        (await storage.getStringList(_dismissedNotificationIdsKey))?.toSet() ??
        <String>{};
    dismissed.addAll(selected.map((notification) => notification.id));
    await storage.setStringList(
      _dismissedNotificationIdsKey,
      dismissed.toList(),
    );

    if (!mounted) return;
    setState(() {
      _selectionMode = false;
      _selectedIds.clear();
    });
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
