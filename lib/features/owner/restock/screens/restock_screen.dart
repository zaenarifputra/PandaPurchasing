import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/utils/dialog_utils.dart';
import '../../../../data/services/app_notification_service.dart';
import '../../../../models/stock_model.dart';
import '../../../../providers/stock_provider.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../providers/repository_providers.dart';
import '../../widgets/owner_bottom_nav.dart';
import '../../widgets/owner_app_bar.dart';

/// Layar Manajemen Restock (Integrated with Stock Repository)
class RestockScreen extends ConsumerStatefulWidget {
  const RestockScreen({super.key});

  @override
  ConsumerState<RestockScreen> createState() => _RestockScreenState();
}

class _RestockScreenState extends ConsumerState<RestockScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _activeTab = 0;

  // ScrollController to detect scroll direction for hiding bottom button
  final ScrollController _scrollController = ScrollController();
  bool _isButtonVisible = true;

  // Map untuk menyimpan quantity restock per stock item
  final Map<String, TextEditingController> _quantityControllers = {};
  final Map<String, TextEditingController> _notesControllers = {};
  RealtimeChannel? _restockChannel;

  // Filter tanggal untuk riwayat restock
  DateTime? _selectedFilterDate;
  bool _isSelectingRestockHistory = false;
  bool _isDeletingRestockHistory = false;
  final Set<String> _selectedRestockIds = {};

  static const Color _primaryRed = Color(0xFFB71C1C);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() => _activeTab = _tabController.index);
      }
    });
    _scrollController.addListener(_onScroll);
    _listenForRestockChanges();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _tabController.dispose();
    _restockChannel?.unsubscribe();
    for (var controller in _quantityControllers.values) {
      controller.dispose();
    }
    for (var controller in _notesControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _listenForRestockChanges() {
    final channelName = 'owner_restock_${identityHashCode(this)}';
    _restockChannel =
        Supabase.instance.client
            .channel(channelName)
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'restock_log',
              callback: (_) {
                if (!mounted) return;
                ref.invalidate(restockHistoryProvider);
                ref.invalidate(allStockItemsProvider);
              },
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'stok_bahan',
              callback: (_) {
                if (!mounted) return;
                ref.invalidate(allStockItemsProvider);
                ref.invalidate(criticalStockItemsProvider);
                ref.invalidate(lowStockItemsProvider);
              },
            )
            .subscribe();
  }

  void _onScroll() {
    if (_scrollController.position.userScrollDirection ==
        ScrollDirection.reverse) {
      // Scrolling down → hide button
      if (_isButtonVisible) {
        setState(() => _isButtonVisible = false);
      }
    } else if (_scrollController.position.userScrollDirection ==
        ScrollDirection.forward) {
      // Scrolling up → show button
      if (!_isButtonVisible) {
        setState(() => _isButtonVisible = true);
      }
    }
  }

  void _switchTab(int index) {
    setState(() {
      _activeTab = index;
      if (index != 1) {
        _isSelectingRestockHistory = false;
        _selectedRestockIds.clear();
      }
    });
    _tabController.animateTo(index);
  }

  void _increment(String stockItemId) {
    final controller = _quantityControllers[stockItemId];
    if (controller != null) {
      final current = int.tryParse(controller.text) ?? 0;
      controller.text = '${current + 1}';
      setState(() {});
    }
  }

  void _decrement(String stockItemId) {
    final controller = _quantityControllers[stockItemId];
    if (controller != null) {
      final current = int.tryParse(controller.text) ?? 0;
      if (current > 0) {
        controller.text = '${current - 1}';
        setState(() {});
      }
    }
  }

  Future<void> _processRestock() async {
    // Collect items with quantity > 0
    final itemsToRestock = <Map<String, dynamic>>[];

    for (final entry in _quantityControllers.entries) {
      final quantity = int.tryParse(entry.value.text) ?? 0;
      if (quantity > 0) {
        itemsToRestock.add({'stockItemId': entry.key, 'quantity': quantity});
      }
    }

    // If no items selected, show dialog
    if (itemsToRestock.isEmpty) {
      final result = await showDialog<String>(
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
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBEE),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.inventory_2_rounded,
                        color: _primaryRed,
                        size: 40.sp,
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Title
                    Text(
                      'Belum Ada Item Dipilih',
                      style: GoogleFonts.lexend(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF201A1A),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8.h),

                    // Description
                    Text(
                      'Pilih item dari daftar atau tambah stok baru',
                      style: GoogleFonts.lexend(
                        fontSize: 13.sp,
                        color: const Color(0xFF534341),
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 24.h),

                    // Buttons
                    Row(
                      children: [
                        // Batal Button
                        Expanded(
                          child: OutlinedButton(
                            onPressed:
                                () => Navigator.pop(dialogContext, 'batal'),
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
                                color: const Color(0xFF534341),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),

                        // Tambah Stok Baru Button
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed:
                                () => Navigator.pop(dialogContext, 'tambah'),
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
                              'Tambah Stok Baru',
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

      // Handle result
      if (result == 'tambah') {
        // Open add new stock modal
        await _showAddNewStockModal();
      }
      return;
    }

    // Show loading dialog
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Center(
            child: Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: _primaryRed),
                  SizedBox(height: 16.h),
                  Text(
                    'Menyimpan restock...',
                    style: GoogleFonts.lexend(
                      fontSize: 14.sp,
                      color: const Color(0xFF201A1A),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );

    try {
      // Get current user
      final currentUser = ref.read(currentUserProvider);
      if (currentUser == null) {
        throw Exception('User tidak ditemukan');
      }

      // Get stock repository
      final stockRepository = ref.read(stockRepositoryProvider);

      // Get all stock items to get the stock details
      final allStockItems = await ref.read(allStockItemsProvider.future);

      // Save each restock item
      for (final item in itemsToRestock) {
        final stockItemId = item['stockItemId'] as String;
        final quantity = item['quantity'] as int;

        // Find stock item details
        final stockItem = allStockItems.firstWhere((s) => s.id == stockItemId);

        // Create restock history object
        final restock = RestockHistory(
          id: '',
          // Will be generated by database
          stockItemId: stockItemId,
          stockItemName: stockItem.name,
          quantity: quantity,
          unit: stockItem.unit,
          restockDate: DateTime.now(),
          recordedBy: currentUser.id,
          recordedByName: currentUser.namaLengkap,
          notes: null,
        );

        // Save to database
        await stockRepository.addRestock(restock);
      }

      // Close loading dialog
      if (!mounted) return;
      Navigator.pop(context);

      // Clear all quantities
      for (final controller in _quantityControllers.values) {
        controller.text = '0';
      }

      // Refresh providers
      ref.invalidate(allStockItemsProvider);
      ref.invalidate(restockHistoryProvider);

      // Create notification for each restocked item
      for (final item in itemsToRestock) {
        final stockItemId = item['stockItemId'] as String;
        final quantity = item['quantity'] as int;
        final stockItem = allStockItems.firstWhere((s) => s.id == stockItemId);
        await AppNotificationService().createNotification(
          type: 'restock',
          title: 'Restock Berhasil',
          message:
              '${stockItem.name} +$quantity ${stockItem.unit.displayName} dicatat oleh ${currentUser.namaLengkap}.',
          sourceTable: 'restock_log',
          sourceId: stockItemId,
        );
      }

      // Auto-switch to Riwayat tab so user sees the new entry
      if (mounted) {
        _switchTab(1);
      }

      // Show success dialog
      if (!mounted) return;
      await showDialog(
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
                    // Success Icon
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_circle_rounded,
                        color: const Color(0xFF4CAF50),
                        size: 48.sp,
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Title
                    Text(
                      'Restock Berhasil!',
                      style: GoogleFonts.lexend(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF201A1A),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8.h),

                    // Description
                    Text(
                      '${itemsToRestock.length} item berhasil ditambahkan ke stok',
                      style: GoogleFonts.lexend(
                        fontSize: 13.sp,
                        color: const Color(0xFF534341),
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 24.h),

                    // OK Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4CAF50),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Text(
                          'OK',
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
              ),
            ),
      );
    } catch (e) {
      // Close loading dialog
      if (!mounted) return;
      Navigator.pop(context);

      // Show error dialog
      if (!mounted) return;
      await showDialog(
        context: context,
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
                    // Error Icon
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBEE),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.error_outline_rounded,
                        color: _primaryRed,
                        size: 48.sp,
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Title
                    Text(
                      'Gagal Menyimpan',
                      style: GoogleFonts.lexend(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF201A1A),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8.h),

                    // Description
                    Text(
                      e.toString(),
                      style: GoogleFonts.lexend(
                        fontSize: 13.sp,
                        color: const Color(0xFF534341),
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 24.h),

                    // OK Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(dialogContext),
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
                          'OK',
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
              ),
            ),
      );
    }
  }

  Future<void> _showAddNewStockModal() async {
    await _showStockItemFormModal();
  }

  Future<void> _showEditStockItemModal(StockItem item) async {
    await _showStockItemFormModal(item: item);
  }

  Future<void> _showStockItemFormModal({StockItem? item}) async {
    final result = await showModalBottomSheet<_StockItemFormResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (sheetContext) => _StockItemFormModal(
            item: item,
            initialCategory:
                item == null ? 'Dimsum' : _displayCategoryForStockItem(item),
          ),
    );

    if (result == null) return;

    try {
      final stockRepository = ref.read(stockRepositoryProvider);
      final allStockItems = await ref.read(allStockItemsProvider.future);
      final duplicateItems =
          allStockItems
              .where(
                (stock) =>
                    stock.name.toLowerCase() == result.name.toLowerCase() &&
                    stock.id != item?.id,
              )
              .toList();

      if (duplicateItems.isNotEmpty) {
        throw Exception('Item stok "${result.name}" sudah ada.');
      }

      if (item == null) {
        final createdStock = await stockRepository.createStockItem(
          StockItem(
            id: '0',
            name: result.name,
            currentQuantity: 0,
            minThreshold: 20,
            maxThreshold: 50,
            unit: StockUnit.pcs,
            category: result.category,
          ),
        );

        if (result.initialQuantity <= 0) {
          await AppNotificationService().createNotification(
            type: 'stok',
            title: 'Item Stok Ditambahkan',
            message:
                '${createdStock.name} ditambahkan ke kategori ${result.category}.',
            sourceTable: 'stok_bahan',
            sourceId: createdStock.id,
          );
        }

        if (result.initialQuantity > 0) {
          final currentUser = ref.read(currentUserProvider);
          if (currentUser == null) {
            throw Exception('User tidak ditemukan');
          }

          final restock = RestockHistory(
            id: '',
            stockItemId: createdStock.id,
            stockItemName: createdStock.name,
            quantity: result.initialQuantity,
            unit: StockUnit.pcs,
            restockDate: DateTime.now(),
            recordedBy: currentUser.id,
            recordedByName: currentUser.namaLengkap,
            notes: null,
          );

          await stockRepository.addRestock(restock);

          await AppNotificationService().createNotification(
            type: 'restock',
            title: 'Restock Berhasil',
            message:
                '${createdStock.name} +${result.initialQuantity} pcs dicatat oleh ${currentUser.namaLengkap}.',
            sourceTable: 'restock_log',
            sourceId: createdStock.id,
          );
        }
      } else {
        final oldName = item.name;
        final oldCategory = _displayCategoryForStockItem(item);
        await stockRepository.updateStockItem(
          item.copyWith(
            name: result.name,
            unit: StockUnit.pcs,
            category: result.category,
          ),
        );
        final changes = <String>[];
        if (oldName != result.name) {
          changes.add('nama dari $oldName menjadi ${result.name}');
        }
        if (oldCategory != result.category) {
          changes.add('kategori dari $oldCategory menjadi ${result.category}');
        }

        await AppNotificationService().createNotification(
          type: 'stok',
          title: 'Item Stok Diperbarui',
          message:
              changes.isEmpty
                  ? '${result.name} berhasil diperbarui.'
                  : '${result.name} berhasil diperbarui: ${changes.join(', ')}.',
          sourceTable: 'stok_bahan',
          sourceId: item.id,
        );
      }

      ref.invalidate(allStockItemsProvider);
      ref.invalidate(criticalStockItemsProvider);
      ref.invalidate(lowStockItemsProvider);
      ref.invalidate(restockHistoryProvider);

      if (mounted) {
        await AppDialogs.showStatusDialog(
          context,
          isSuccess: true,
          title: 'Berhasil',
          message:
              item == null
                  ? '${result.name} berhasil ditambahkan.'
                  : '${result.name} berhasil diperbarui.',
        );
      }
    } catch (e) {
      if (mounted) {
        await AppDialogs.showStatusDialog(
          context,
          isSuccess: false,
          title: item == null ? 'Gagal Menambah' : 'Gagal Mengedit',
          message: e.toString(),
        );
      }
    }
  }

  /// Confirm and delete a stock item from the Input Restock tab
  Future<void> _confirmDeleteStockItem(StockItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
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
                  // Warning Icon
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFEBEE),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.delete_forever_rounded,
                      color: _primaryRed,
                      size: 40.sp,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    'Hapus Stok?',
                    style: GoogleFonts.lexend(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF201A1A),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Stok "${item.name}" akan dihapus permanen dari daftar.\nSisa: ${item.currentQuantity} ${item.unit.displayName}',
                    style: GoogleFonts.lexend(
                      fontSize: 13.sp,
                      color: const Color(0xFF534341),
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 24.h),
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
                              color: const Color(0xFF534341),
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

    try {
      final repository = ref.read(stockRepositoryProvider);
      await repository.deleteStockItem(item.id);

      // Clean up controller
      _quantityControllers[item.id]?.dispose();
      _quantityControllers.remove(item.id);
      _notesControllers[item.id]?.dispose();
      _notesControllers.remove(item.id);

      // Refresh providers
      ref.invalidate(allStockItemsProvider);
      ref.invalidate(criticalStockItemsProvider);
      ref.invalidate(lowStockItemsProvider);

      if (mounted) {
        await AppDialogs.showStatusDialog(
          context,
          isSuccess: true,
          title: 'Berhasil',
          message: '${item.name} berhasil dihapus.',
        );
      }
    } catch (e) {
      if (mounted) {
        await AppDialogs.showStatusDialog(
          context,
          isSuccess: false,
          title: 'Gagal Menghapus',
          message: 'Gagal menghapus: ${e.toString()}',
        );
      }
    }
  }

  Future<void> _deleteRestockHistories(
    List<RestockHistory> items, {
    required bool isFilteredDelete,
  }) async {
    if (items.isEmpty || _isDeletingRestockHistory) return;

    final confirmed = await showDialog<bool>(
      context: context,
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
                  // Warning Icon
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFEBEE),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.delete_forever_rounded,
                      color: _primaryRed,
                      size: 40.sp,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    items.length == 1
                        ? 'Hapus Riwayat Restock?'
                        : 'Hapus ${items.length} Riwayat Restock?',
                    style: GoogleFonts.lexend(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF201A1A),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    items.length == 1
                        ? '${items.first.stockItemName} +${items.first.quantity} ${items.first.unit.displayName}\nHanya riwayat yang dihapus. Stok tidak berubah.'
                        : isFilteredDelete
                        ? 'Semua riwayat yang sedang tampil setelah filter akan dihapus. Stok bahan tidak akan berubah.'
                        : 'Riwayat yang dipilih akan dihapus. Stok bahan tidak akan berubah.',
                    style: GoogleFonts.lexend(
                      fontSize: 13.sp,
                      color: const Color(0xFF534341),
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 24.h),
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
                              color: const Color(0xFF534341),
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

    setState(() => _isDeletingRestockHistory = true);
    try {
      final repository = ref.read(stockRepositoryProvider);
      for (final item in items) {
        await repository.deleteRestock(item.id);
      }

      ref.invalidate(restockHistoryProvider);
      ref.invalidate(allStockItemsProvider);
      ref.invalidate(criticalStockItemsProvider);
      ref.invalidate(lowStockItemsProvider);

      if (mounted) {
        setState(() {
          _isDeletingRestockHistory = false;
          _isSelectingRestockHistory = false;
          _selectedRestockIds.clear();
        });
        await AppDialogs.showStatusDialog(
          context,
          isSuccess: true,
          title: 'Berhasil',
          message:
              items.length == 1
                  ? 'Riwayat restock berhasil dihapus.'
                  : '${items.length} riwayat restock berhasil dihapus.',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isDeletingRestockHistory = false);
        await AppDialogs.showStatusDialog(
          context,
          isSuccess: false,
          title: 'Gagal Menghapus',
          message: 'Gagal menghapus restock: ${e.toString()}',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F2),
      appBar: _buildAppBar(),
      body: TabBarView(
        controller: _tabController,
        physics: const NeverScrollableScrollPhysics(),
        children: [_buildInputRestockTab(), _buildRiwayatRestockTab()],
      ),
      bottomNavigationBar: const OwnerBottomNav(currentIndex: 2),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return OwnerAppBar(
      title: 'Tambah Stok Bahan Baku',
      extraActions: const [],
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(64.h),
        child: Container(
          color: const Color(0xFFFEF5F5),
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 12.h),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(30.r),
            ),
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _switchTab(0),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      decoration: BoxDecoration(
                        color:
                            _activeTab == 0 ? _primaryRed : Colors.transparent,
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      child: Text(
                        'Input Restock',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.lexend(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color:
                              _activeTab == 0 ? Colors.white : Colors.grey[600],
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _switchTab(1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      decoration: BoxDecoration(
                        color:
                            _activeTab == 1 ? _primaryRed : Colors.transparent,
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      child: Text(
                        'Riwayat Restock',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.lexend(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color:
                              _activeTab == 1 ? Colors.white : Colors.grey[600],
                        ),
                      ),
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

  Widget _buildInputRestockTab() {
    final stockItemsAsync = ref.watch(allStockItemsProvider);

    return stockItemsAsync.when(
      data: (stockItems) {
        if (stockItems.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 56.sp,
                  color: Colors.grey[400],
                ),
                SizedBox(height: 16.h),
                Text(
                  'Belum ada stock item',
                  style: GoogleFonts.lexend(
                    fontSize: 15.sp,
                    color: Colors.grey[500],
                  ),
                ),
                SizedBox(height: 20.h),
                ElevatedButton.icon(
                  onPressed: _showAddNewStockModal,
                  icon: Icon(Icons.add_rounded, size: 18.sp),
                  label: Text(
                    'Tambah Item Stok',
                    style: GoogleFonts.lexend(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryRed,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.w,
                      vertical: 12.h,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // Group stock items by display category. Dimsum ingredients are shared
        // across kukus, bakaran, and mentai menus.
        final Map<String, List<StockItem>> grouped = {};
        for (final item in stockItems) {
          final cat = _displayCategoryForStockItem(item);
          grouped.putIfAbsent(cat, () => []).add(item);
        }

        for (final items in grouped.values) {
          items.sort(_compareStockItems);
        }

        // Define category display order & styling
        final categoryOrder = ['Dimsum', 'Saus', 'Barang', 'Lainnya'];
        final sortedCategories =
            grouped.keys.toList()..sort((a, b) {
              final ia = categoryOrder.indexOf(a);
              final ib = categoryOrder.indexOf(b);
              return (ia == -1 ? 99 : ia).compareTo(ib == -1 ? 99 : ib);
            });

        return Column(
          children: [
            // List items (scrollable)
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                children: [
                  _buildStockListToolbar(stockItems.length),
                  SizedBox(height: 16.h),
                  for (final category in sortedCategories) ...[
                    // Category section header
                    _buildCategorySectionHeader(
                      category,
                      grouped[category]!.length,
                    ),
                    SizedBox(height: 10.h),
                    // Items in this category
                    for (final item in grouped[category]!) ...[
                      Builder(
                        builder: (context) {
                          _quantityControllers.putIfAbsent(
                            item.id,
                            () => TextEditingController(text: '0'),
                          );
                          final quantity =
                              int.tryParse(
                                _quantityControllers[item.id]?.text ?? '0',
                              ) ??
                              0;
                          _notesControllers.putIfAbsent(
                            item.id,
                            () => TextEditingController(),
                          );
                          return _buildStockItemCard(item, quantity);
                        },
                      ),
                    ],
                    SizedBox(height: 16.h),
                  ],
                ],
              ),
            ),
            // Bottom button (hides on scroll down, shows on scroll up)
            AnimatedSlide(
              duration: const Duration(milliseconds: 300),
              offset: _isButtonVisible ? Offset.zero : const Offset(0, 1),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: _isButtonVisible ? 1.0 : 0.0,
                child: Container(
                  color: const Color(0xFFFEF5F5),
                  padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 14.h),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _processRestock,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryRed,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        elevation: 4,
                        shadowColor: _primaryRed.withValues(alpha: 0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        'Tambah Restock',
                        style: GoogleFonts.lexend(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (error, stack) => Center(
            child: Text(
              'Error: $error',
              style: GoogleFonts.lexend(color: Colors.red),
            ),
          ),
    );
  }

  Widget _buildStockListToolbar(int totalItems) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3F3),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              color: _primaryRed,
              size: 20.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daftar Item Stok',
                  style: GoogleFonts.lexend(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF201A1A),
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  '$totalItems item tersimpan',
                  style: GoogleFonts.lexend(
                    fontSize: 11.sp,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          ElevatedButton.icon(
            onPressed: _showAddNewStockModal,
            icon: Icon(Icons.add_rounded, size: 16.sp),
            label: Text(
              'Tambah',
              style: GoogleFonts.lexend(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryRed,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySectionHeader(String category, int count) {
    final accent = _categoryAccentColor(category);
    final icon = _categoryIcon(category);
    final subtitle = _categorySubtitle(category);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Container(
            width: 34.w,
            height: 34.w,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(9.r),
            ),
            child: Icon(icon, color: accent, size: 18.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category,
                  style: GoogleFonts.lexend(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1E1E1E),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  style: GoogleFonts.lexend(
                    fontSize: 11.sp,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              '$count Item',
              style: GoogleFonts.lexend(
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _categoryAccentColor(String category) {
    switch (category) {
      case 'Dimsum':
        return _primaryRed;
      case 'Saus':
        return const Color(0xFFE65100);
      case 'Barang':
        return const Color(0xFF0F766E);
      default:
        return const Color(0xFF64748B);
    }
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Dimsum':
        return Icons.restaurant_menu_rounded;
      case 'Saus':
        return Icons.local_dining_rounded;
      case 'Barang':
        return Icons.inventory_2_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  String _categorySubtitle(String category) {
    switch (category) {
      case 'Dimsum':
        return 'Base produk utama';
      case 'Saus':
        return 'Saus dan condiment';
      case 'Barang':
        return 'Kemasan dan operasional';
      default:
        return 'Item stok lainnya';
    }
  }

  String _displayCategoryForStockItem(StockItem item) {
    final name = item.name.toLowerCase().replaceAll('_', ' ');
    final category = (item.category ?? '').toLowerCase();

    if (_isDimsumStockName(name) ||
        category.contains('dimsum') ||
        category.contains('kukus') ||
        category.contains('bakar') ||
        category.contains('mentai')) {
      return 'Dimsum';
    }

    if (category.contains('saus') || _isSauceStockName(name)) {
      return 'Saus';
    }

    if (category.contains('barang') || _isOperationalStockName(name)) {
      return 'Barang';
    }

    return item.category?.trim().isNotEmpty == true
        ? item.category!
        : 'Lainnya';
  }

  int _compareStockItems(StockItem a, StockItem b) {
    final aIndex = _dimsumStockSortIndex(a.name);
    final bIndex = _dimsumStockSortIndex(b.name);
    if (aIndex != bIndex) return aIndex.compareTo(bIndex);
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }

  int _dimsumStockSortIndex(String name) {
    final value = name.toLowerCase().replaceAll('_', ' ');
    const order = [
      'ayam ori',
      'ayam original',
      'ayam udang',
      'smokebeef',
      'smoke beef',
      'keju',
      'nori',
      'lumpia',
    ];
    final index = order.indexWhere((keyword) => value.contains(keyword));
    return index == -1 ? 99 : index;
  }

  bool _isDimsumStockName(String value) {
    const keywords = [
      'ayam ori',
      'ayam original',
      'ayam udang',
      'smokebeef',
      'smoke beef',
      'keju',
      'nori',
      'lumpia',
    ];
    return keywords.any(value.contains);
  }

  bool _isSauceStockName(String value) {
    const keywords = [
      'saus',
      'sambal',
      'chili',
      'cabe',
      'mayones',
      'mayo',
      'mentai sauce',
    ];
    return keywords.any(value.contains);
  }

  bool _isOperationalStockName(String value) {
    const keywords = [
      'kemasan',
      'kotak',
      'box',
      'mika',
      'sumpit',
      'tusuk',
      'plastik',
      'kantong',
      'sendok',
      'garpu',
      'tisu',
      'cup',
      'gelas',
      'label',
    ];
    return keywords.any(value.contains);
  }

  Widget _buildStockItemCard(StockItem item, int quantity) {
    final controller = _quantityControllers[item.id]!;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: GoogleFonts.lexend(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E1E1E),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'Sisa: ${item.currentQuantity} pcs',
                      style: GoogleFonts.lexend(
                        fontSize: 13.sp,
                        color: const Color(0xFF1E1E1E),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              _buildStockCardIconButton(
                icon: Icons.edit_outlined,
                color: const Color(0xFF374151),
                onTap: () => _showEditStockItemModal(item),
              ),
              SizedBox(width: 8.w),
              _buildStockCardIconButton(
                icon: Icons.delete_outline,
                color: _primaryRed,
                onTap: () => _confirmDeleteStockItem(item),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Text(
                'Tambah',
                style: GoogleFonts.lexend(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey[600],
                ),
              ),
              const Spacer(),
              Container(
                height: 44.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => _decrement(item.id),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        alignment: Alignment.center,
                        child: Text(
                          '-',
                          style: GoogleFonts.lexend(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w500,
                            color: _primaryRed,
                          ),
                        ),
                      ),
                    ),
                    Container(width: 1, height: 44.h, color: Colors.grey[200]),
                    Container(
                      width: 54.w,
                      height: 44.h,
                      color:
                          quantity > 0 ? const Color(0xFFFFF0F1) : Colors.white,
                      alignment: Alignment.center,
                      child: TextField(
                        controller: controller,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.lexend(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: _primaryRed,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (value) {
                          if (value.startsWith('0') && value.length > 1) {
                            controller.text = int.parse(value).toString();
                            controller.selection = TextSelection.fromPosition(
                              TextPosition(offset: controller.text.length),
                            );
                          }
                          if (value.isEmpty) {
                            controller.text = '0';
                            controller.selection = TextSelection.fromPosition(
                              const TextPosition(offset: 1),
                            );
                          }
                          setState(() {});
                        },
                      ),
                    ),
                    Container(width: 1, height: 44.h, color: Colors.grey[200]),
                    GestureDetector(
                      onTap: () => _increment(item.id),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        alignment: Alignment.center,
                        child: Text(
                          '+',
                          style: GoogleFonts.lexend(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w500,
                            color: _primaryRed,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStockCardIconButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.grey[50],
      borderRadius: BorderRadius.circular(9.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9.r),
        child: SizedBox(
          width: 34.w,
          height: 34.w,
          child: Icon(icon, color: color, size: 18.sp),
        ),
      ),
    );
  }

  Widget _buildDateFilterButton() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_selectedFilterDate != null)
          InkWell(
            onTap: () {
              setState(() {
                _selectedFilterDate = null;
                _isSelectingRestockHistory = false;
                _selectedRestockIds.clear();
              });
            },
            borderRadius: BorderRadius.circular(20.r),
            child: Container(
              margin: EdgeInsets.only(right: 8.w),
              padding: EdgeInsets.all(8.w),
              decoration: const BoxDecoration(
                color: Color(0xFFFFEBEE),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.close_rounded, size: 16.sp, color: _primaryRed),
            ),
          ),
        InkWell(
          onTap: () async {
            final selected = await showDatePicker(
              context: context,
              initialDate: _selectedFilterDate ?? DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: const ColorScheme.light(
                      primary: _primaryRed,
                      onPrimary: Colors.white,
                      onSurface: Colors.black,
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (selected != null) {
              setState(() {
                _selectedFilterDate = selected;
                _isSelectingRestockHistory = false;
                _selectedRestockIds.clear();
              });
            }
          },
          borderRadius: BorderRadius.circular(20.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color:
                  _selectedFilterDate != null
                      ? const Color(0xFFFFEBEE)
                      : Colors.white,
              border: Border.all(
                color:
                    _selectedFilterDate != null
                        ? _primaryRed
                        : Colors.grey[300]!,
              ),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 14.sp,
                  color:
                      _selectedFilterDate != null
                          ? _primaryRed
                          : Colors.grey[700],
                ),
                SizedBox(width: 8.w),
                Text(
                  _selectedFilterDate != null
                      ? '${_selectedFilterDate!.day}/${_selectedFilterDate!.month}/${_selectedFilterDate!.year}'
                      : 'Filter Tanggal',
                  style: GoogleFonts.lexend(
                    fontSize: 12.sp,
                    fontWeight:
                        _selectedFilterDate != null
                            ? FontWeight.w600
                            : FontWeight.w400,
                    color:
                        _selectedFilterDate != null
                            ? _primaryRed
                            : Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryActionChip({
    required String label,
    required IconData icon,
    required VoidCallback? onTap,
    bool isDanger = false,
  }) {
    final isDisabled = onTap == null;
    final color = isDanger ? _primaryRed : const Color(0xFF534341);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isDanger ? const Color(0xFFFFEBEE) : Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color:
                isDisabled
                    ? Colors.grey[300]!
                    : isDanger
                    ? const Color(0xFFFFCDD2)
                    : Colors.grey[300]!,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15.sp,
              color: isDisabled ? Colors.grey[400] : color,
            ),
            SizedBox(width: 6.w),
            Text(
              label,
              style: GoogleFonts.lexend(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: isDisabled ? Colors.grey[400] : color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiwayatRestockTab() {
    final historyAsync = ref.watch(restockHistoryProvider);

    return historyAsync.when(
      data: (history) {
        if (history.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 56.sp, color: Colors.grey[400]),
                SizedBox(height: 16.h),
                Text(
                  'Belum ada riwayat restock',
                  style: GoogleFonts.lexend(
                    fontSize: 15.sp,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          );
        }

        // Filter data berdasarkan tanggal yang dipilih
        final filteredHistory =
            _selectedFilterDate == null
                ? history
                : history.where((item) {
                  return item.restockDate.year == _selectedFilterDate!.year &&
                      item.restockDate.month == _selectedFilterDate!.month &&
                      item.restockDate.day == _selectedFilterDate!.day;
                }).toList();
        final selectedFilteredHistory =
            filteredHistory
                .where((item) => _selectedRestockIds.contains(item.id))
                .toList();
        final isAllFilteredSelected =
            filteredHistory.isNotEmpty &&
            selectedFilteredHistory.length == filteredHistory.length;

        return Column(
          children: [
            // Filter Header
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Riwayat',
                        style: GoogleFonts.lexend(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF201A1A),
                        ),
                      ),
                      _buildDateFilterButton(),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children:
                        _isSelectingRestockHistory
                            ? [
                              _buildHistoryActionChip(
                                label: 'Batal',
                                icon: Icons.close_rounded,
                                onTap:
                                    _isDeletingRestockHistory
                                        ? null
                                        : () {
                                          setState(() {
                                            _isSelectingRestockHistory = false;
                                            _selectedRestockIds.clear();
                                          });
                                        },
                              ),
                              _buildHistoryActionChip(
                                label:
                                    isAllFilteredSelected
                                        ? 'Kosongkan'
                                        : 'Pilih Semua',
                                icon:
                                    isAllFilteredSelected
                                        ? Icons.check_box_outline_blank
                                        : Icons.select_all_rounded,
                                onTap:
                                    _isDeletingRestockHistory ||
                                            filteredHistory.isEmpty
                                        ? null
                                        : () {
                                          setState(() {
                                            if (isAllFilteredSelected) {
                                              for (final item
                                                  in filteredHistory) {
                                                _selectedRestockIds.remove(
                                                  item.id,
                                                );
                                              }
                                            } else {
                                              _selectedRestockIds.addAll(
                                                filteredHistory.map(
                                                  (item) => item.id,
                                                ),
                                              );
                                            }
                                          });
                                        },
                              ),
                              _buildHistoryActionChip(
                                label:
                                    selectedFilteredHistory.isEmpty
                                        ? 'Hapus'
                                        : 'Hapus (${selectedFilteredHistory.length})',
                                icon: Icons.delete_outline,
                                isDanger: true,
                                onTap:
                                    _isDeletingRestockHistory ||
                                            selectedFilteredHistory.isEmpty
                                        ? null
                                        : () => _deleteRestockHistories(
                                          selectedFilteredHistory,
                                          isFilteredDelete: false,
                                        ),
                              ),
                            ]
                            : [
                              _buildHistoryActionChip(
                                label: 'Pilih',
                                icon: Icons.checklist_rounded,
                                onTap:
                                    filteredHistory.isEmpty
                                        ? null
                                        : () {
                                          setState(() {
                                            _isSelectingRestockHistory = true;
                                            _selectedRestockIds.clear();
                                          });
                                        },
                              ),
                              _buildHistoryActionChip(
                                label:
                                    _selectedFilterDate == null
                                        ? 'Hapus Semua'
                                        : 'Hapus Filter',
                                icon: Icons.delete_sweep_outlined,
                                isDanger: true,
                                onTap:
                                    filteredHistory.isEmpty ||
                                            _isDeletingRestockHistory
                                        ? null
                                        : () => _deleteRestockHistories(
                                          filteredHistory,
                                          isFilteredDelete:
                                              _selectedFilterDate != null,
                                        ),
                              ),
                            ],
                  ),
                ],
              ),
            ),

            // List View
            Expanded(
              child:
                  filteredHistory.isEmpty
                      ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.history,
                              size: 56.sp,
                              color: Colors.grey[400],
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              _selectedFilterDate != null
                                  ? 'Tidak ada riwayat restock di tanggal ini'
                                  : 'Belum ada riwayat restock',
                              style: GoogleFonts.lexend(
                                fontSize: 15.sp,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      )
                      : ListView.builder(
                        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
                        itemCount: filteredHistory.length,
                        itemBuilder: (context, index) {
                          final item = filteredHistory[index];
                          return Container(
                            margin: EdgeInsets.only(bottom: 12.h),
                            padding: EdgeInsets.all(14.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(color: Colors.grey[200]!),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    if (_isSelectingRestockHistory) ...[
                                      Checkbox(
                                        value: _selectedRestockIds.contains(
                                          item.id,
                                        ),
                                        activeColor: _primaryRed,
                                        onChanged:
                                            _isDeletingRestockHistory
                                                ? null
                                                : (checked) {
                                                  setState(() {
                                                    if (checked == true) {
                                                      _selectedRestockIds.add(
                                                        item.id,
                                                      );
                                                    } else {
                                                      _selectedRestockIds
                                                          .remove(item.id);
                                                    }
                                                  });
                                                },
                                      ),
                                      SizedBox(width: 4.w),
                                    ],
                                    Container(
                                      padding: EdgeInsets.all(8.w),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFEBEE),
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.add_circle_outline,
                                        color: _primaryRed,
                                        size: 20.sp,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.stockItemName,
                                            style: GoogleFonts.lexend(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF201A1A),
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            '+${item.quantity} ${item.unit.displayName}',
                                            style: GoogleFonts.lexend(
                                              fontSize: 12.sp,
                                              color: _primaryRed,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          _formatDate(item.restockDate),
                                          style: GoogleFonts.lexend(
                                            fontSize: 11.sp,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                        Text(
                                          _formatTime(item.restockDate),
                                          style: GoogleFonts.lexend(
                                            fontSize: 11.sp,
                                            color: Colors.grey[500],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                if (item.notes != null) ...[
                                  SizedBox(height: 8.h),
                                  Container(
                                    padding: EdgeInsets.all(8.w),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[50],
                                      borderRadius: BorderRadius.circular(6.r),
                                    ),
                                    child: Text(
                                      item.notes!,
                                      style: GoogleFonts.lexend(
                                        fontSize: 11.sp,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (error, stack) => Center(
            child: Text(
              'Error: $error',
              style: GoogleFonts.lexend(color: Colors.red),
            ),
          ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _StockItemFormResult {
  const _StockItemFormResult({
    required this.name,
    required this.category,
    required this.initialQuantity,
  });

  final String name;
  final String category;
  final int initialQuantity;
}

class _StockItemFormModal extends StatefulWidget {
  const _StockItemFormModal({required this.initialCategory, this.item});

  final StockItem? item;
  final String initialCategory;

  @override
  State<_StockItemFormModal> createState() => _StockItemFormModalState();
}

class _StockItemFormModalState extends State<_StockItemFormModal> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController(
    text: '0',
  );

  static const Color _primaryRed = Color(0xFFB71C1C);
  static const String _fixedUnit = 'Pcs';
  static const List<String> _categories = ['Dimsum', 'Saus', 'Barang'];

  late String _selectedCategory;

  bool get _isEdit => widget.item != null;

  bool get _canSave {
    final quantity = int.tryParse(_quantityController.text) ?? 0;
    return _nameController.text.trim().isNotEmpty && quantity >= 0;
  }

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _nameController.text = item?.name ?? '';
    _selectedCategory =
        _categories.contains(widget.initialCategory)
            ? widget.initialCategory
            : 'Barang';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_canSave) return;
    Navigator.pop(
      context,
      _StockItemFormResult(
        name: _nameController.text.trim(),
        category: _selectedCategory,
        initialQuantity:
            _isEdit ? 0 : int.tryParse(_quantityController.text) ?? 0,
      ),
    );
  }

  void _incrementQuantity() {
    final current = int.tryParse(_quantityController.text) ?? 0;
    _quantityController.text = '${current + 1}';
    setState(() {});
  }

  void _decrementQuantity() {
    final current = int.tryParse(_quantityController.text) ?? 0;
    if (current > 0) {
      _quantityController.text = '${current - 1}';
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEdit ? 'Edit Item Stok' : 'Tambah Item Stok',
                      style: GoogleFonts.lexend(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF201A1A),
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, size: 20),
                      padding: EdgeInsets.all(8.w),
                      constraints: const BoxConstraints(),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18.h),
              Text(
                'Nama Item',
                style: GoogleFonts.lexend(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF201A1A),
                ),
              ),
              SizedBox(height: 8.h),
              TextField(
                controller: _nameController,
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Misal: Saus Sambal',
                  hintStyle: GoogleFonts.lexend(
                    fontSize: 13.sp,
                    color: Colors.grey[400],
                  ),
                  prefixIcon: Icon(
                    Icons.inventory_2_outlined,
                    color: Colors.grey[400],
                    size: 20.sp,
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.r),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 13.h,
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Kategori',
                style: GoogleFonts.lexend(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF201A1A),
                ),
              ),
              SizedBox(height: 8.h),
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(10.r),
                ),
                padding: EdgeInsets.all(4.w),
                child: Row(
                  children:
                      _categories
                          .map((category) => _buildCategoryOption(category))
                          .toList(),
                ),
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(child: _buildFixedUnitField()),
                  if (!_isEdit) ...[
                    SizedBox(width: 14.w),
                    Expanded(child: _buildInitialQuantityField()),
                  ],
                ],
              ),
              SizedBox(height: 18.h),
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3F3),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: _primaryRed,
                      size: 18.sp,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        'Dimsum dipakai sebagai base produk. Mix dan mentai tetap mengambil stok dari item dimsum utama.',
                        style: GoogleFonts.lexend(
                          fontSize: 11.sp,
                          color: _primaryRed,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _canSave ? _save : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryRed,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey[300],
                    elevation: 0,
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    _isEdit ? 'Simpan Perubahan' : 'Tambah Item Stok',
                    style: GoogleFonts.lexend(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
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

  Widget _buildCategoryOption(String category) {
    final isSelected = _selectedCategory == category;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedCategory = category),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Text(
            category,
            textAlign: TextAlign.center,
            style: GoogleFonts.lexend(
              fontSize: 12.sp,
              fontWeight: FontWeight.w800,
              color: isSelected ? _primaryRed : Colors.grey[600],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFixedUnitField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Satuan',
          style: GoogleFonts.lexend(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF201A1A),
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3F3),
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: const Color(0xFFFFD5D5)),
          ),
          child: Row(
            children: [
              Icon(Icons.lock_outline_rounded, color: _primaryRed, size: 16.sp),
              SizedBox(width: 8.w),
              Text(
                _fixedUnit,
                style: GoogleFonts.lexend(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w800,
                  color: _primaryRed,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInitialQuantityField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Jumlah Awal',
          style: GoogleFonts.lexend(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF201A1A),
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(10.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          child: Row(
            children: [
              IconButton(
                onPressed: _decrementQuantity,
                icon: Icon(Icons.remove, size: 18.sp, color: _primaryRed),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              Expanded(
                child: TextField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.lexend(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: _primaryRed,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              IconButton(
                onPressed: _incrementQuantity,
                icon: Icon(Icons.add, size: 18.sp, color: _primaryRed),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
