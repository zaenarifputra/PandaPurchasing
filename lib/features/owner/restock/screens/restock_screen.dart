import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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
    setState(() => _activeTab = index);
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
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => _AddNewStockModal(
            onAdd: (stockName, quantity, unit, notes) {
              // Handle adding new stock item to restock list
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$stockName ditambahkan ke daftar restock'),
                  backgroundColor: _primaryRed,
                ),
              );
            },
          ),
    );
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
              ],
            ),
          );
        }

        return Column(
          children: [
            // List items (scrollable)
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                itemCount: stockItems.length,
                itemBuilder: (context, index) {
                  final item = stockItems[index];

                  // Initialize quantity controller if not exists
                  _quantityControllers.putIfAbsent(
                    item.id,
                    () => TextEditingController(text: '0'),
                  );

                  final quantity =
                      int.tryParse(
                        _quantityControllers[item.id]?.text ?? '0',
                      ) ??
                      0;

                  // Initialize notes controller if not exists
                  _notesControllers.putIfAbsent(
                    item.id,
                    () => TextEditingController(),
                  );

                  return _buildStockItemCard(item, quantity);
                },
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left Side: Name and Sisa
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
                  'Sisa: ${item.currentQuantity} ${item.unit.displayName}',
                  style: GoogleFonts.lexend(
                    fontSize: 14.sp,
                    color: const Color(0xFF1E1E1E),
                  ),
                ),
              ],
            ),
          ),

          // Right Side: Counter and Delete
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Counter Box
              Container(
                height: 44.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Row(
                  children: [
                    // Minus Button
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

                    // Vertical Divider
                    Container(width: 1, height: 44.h, color: Colors.grey[200]),

                    // Quantity Value
                    Container(
                      width: 48.w,
                      height: 44.h,
                      color:
                          quantity > 0
                              ? const Color(0xFFFFF0F1)
                              : Colors.transparent,
                      alignment: Alignment.center,
                      child: Text(
                        controller.text.isEmpty ? '0' : controller.text,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.lexend(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: _primaryRed,
                        ),
                      ),
                    ),

                    // Vertical Divider
                    Container(width: 1, height: 44.h, color: Colors.grey[200]),

                    // Plus Button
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

              SizedBox(width: 14.w),

              // Delete Button
              GestureDetector(
                onTap: () {
                  controller.text = '0';
                  setState(() {});
                },
                child: Icon(
                  Icons.delete_outline,
                  color: Colors.black87,
                  size: 24.sp,
                ),
              ),
            ],
          ),
        ],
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

        return ListView.builder(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
          itemCount: history.length,
          itemBuilder: (context, index) {
            final item = history[index];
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
                      Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(8.r),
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
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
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

/// Modal untuk menambah stok baru
class _AddNewStockModal extends StatefulWidget {
  final Function(String stockName, int quantity, String unit, String? notes)
  onAdd;

  const _AddNewStockModal({required this.onAdd});

  @override
  State<_AddNewStockModal> createState() => _AddNewStockModalState();
}

class _AddNewStockModalState extends State<_AddNewStockModal> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _customItemController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController(
    text: '10',
  );

  String _selectedUnit = 'Porsi';
  bool _isCustomItem = false;
  String? _selectedMenuItem;

  static const Color _primaryRed = Color(0xFFB71C1C);

  final List<String> _menuItems = [
    'Ayam Original',
    'Keju',
    'Nori',
    'Saus BBQ',
    'Ayam Udang',
    'Smokebeef',
    'Lumpia',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _customItemController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  List<String> get _filteredMenuItems {
    if (_searchController.text.isEmpty) return _menuItems;
    return _menuItems
        .where(
          (item) =>
              item.toLowerCase().contains(_searchController.text.toLowerCase()),
        )
        .toList();
  }

  bool get _canAdd {
    final quantity = int.tryParse(_quantityController.text) ?? 0;
    if (_isCustomItem) {
      return _customItemController.text.trim().isNotEmpty && quantity > 0;
    }
    return _selectedMenuItem != null && quantity > 0;
  }

  void _handleAdd() {
    if (!_canAdd) return;

    final stockName =
        _isCustomItem ? _customItemController.text.trim() : _selectedMenuItem!;
    final quantity = int.tryParse(_quantityController.text) ?? 0;

    widget.onAdd(stockName, quantity, _selectedUnit, null);
    Navigator.pop(context);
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 16.w, 16.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tambah Stok Baru',
                      style: GoogleFonts.lexend(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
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
            ),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Error message
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.close, color: Colors.red[700], size: 18.sp),
                        SizedBox(width: 8.w),
                        Text(
                          'Pilih dari Menu',
                          style: GoogleFonts.lexend(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.red[700],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16.h),

                  // Search bar
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Cari bahan makanan...',
                      hintStyle: GoogleFonts.lexend(
                        fontSize: 13.sp,
                        color: Colors.grey[400],
                      ),
                      prefixIcon: Icon(
                        Icons.search,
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
                        vertical: 12.h,
                      ),
                    ),
                  ),

                  SizedBox(height: 16.h),

                  // Menu chips
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children:
                        _filteredMenuItems.map((item) {
                          final isSelected = _selectedMenuItem == item;
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedMenuItem = isSelected ? null : item;
                                _isCustomItem = false;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 10.h,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected ? _primaryRed : Colors.white,
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color:
                                      isSelected
                                          ? _primaryRed
                                          : Colors.grey[300]!,
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (isSelected)
                                    Padding(
                                      padding: EdgeInsets.only(right: 6.w),
                                      child: Icon(
                                        Icons.check_circle,
                                        size: 16.sp,
                                        color: Colors.white,
                                      ),
                                    ),
                                  Text(
                                    item,
                                    style: GoogleFonts.lexend(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          isSelected
                                              ? Colors.white
                                              : Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                  ),

                  SizedBox(height: 20.h),

                  // Divider with "ATAU"
                  Row(
                    children: [
                      Expanded(child: Divider(color: Colors.grey[300])),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        child: Text(
                          'ATAU',
                          style: GoogleFonts.lexend(
                            fontSize: 11.sp,
                            color: Colors.grey[500],
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: Colors.grey[300])),
                    ],
                  ),

                  SizedBox(height: 20.h),

                  // Checkbox: Tambah Baru (Luar Menu)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _isCustomItem = !_isCustomItem;
                        if (_isCustomItem) {
                          _selectedMenuItem = null;
                        }
                      });
                    },
                    child: Row(
                      children: [
                        Container(
                          width: 22.w,
                          height: 22.w,
                          decoration: BoxDecoration(
                            color: _isCustomItem ? _primaryRed : Colors.white,
                            border: Border.all(
                              color:
                                  _isCustomItem
                                      ? _primaryRed
                                      : Colors.grey[400]!,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child:
                              _isCustomItem
                                  ? Icon(
                                    Icons.check,
                                    size: 16.sp,
                                    color: Colors.white,
                                  )
                                  : null,
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          'Tambah Baru (Luar Menu)',
                          style: GoogleFonts.lexend(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF201A1A),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Custom item input
                  if (_isCustomItem) ...[
                    SizedBox(height: 12.h),
                    TextField(
                      controller: _customItemController,
                      decoration: InputDecoration(
                        hintText: 'Misal: Sumpit, Plastik Takeaway...',
                        hintStyle: GoogleFonts.lexend(
                          fontSize: 13.sp,
                          color: Colors.grey[400],
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 12.h,
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      '*Aktifkan kotak centang di atas untuk mengisi item baru',
                      style: GoogleFonts.lexend(
                        fontSize: 11.sp,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],

                  SizedBox(height: 20.h),

                  // Jumlah dan Satuan (Side by Side)
                  Row(
                    children: [
                      // Jumlah
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Jumlah',
                              style: GoogleFonts.lexend(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF201A1A),
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 4.h,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  IconButton(
                                    onPressed: _decrementQuantity,
                                    icon: Icon(
                                      Icons.remove,
                                      size: 20.sp,
                                      color: _primaryRed,
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                  Expanded(
                                    child: TextField(
                                      controller: _quantityController,
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.lexend(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.w700,
                                        color: _primaryRed,
                                      ),
                                      decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                      onChanged: (value) {
                                        setState(() {});
                                      },
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: _incrementQuantity,
                                    icon: Icon(
                                      Icons.add,
                                      size: 20.sp,
                                      color: _primaryRed,
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(width: 16.w),

                      // Satuan
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Satuan',
                              style: GoogleFonts.lexend(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF201A1A),
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              padding: EdgeInsets.all(4.w),
                              child: Row(
                                children: [
                                  // Porsi Button
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedUnit = 'Porsi';
                                        });
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 10.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              _selectedUnit == 'Porsi'
                                                  ? Colors.white
                                                  : Colors.transparent,
                                          borderRadius: BorderRadius.circular(
                                            8.r,
                                          ),
                                        ),
                                        child: Text(
                                          'Porsi',
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.lexend(
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w600,
                                            color:
                                                _selectedUnit == 'Porsi'
                                                    ? _primaryRed
                                                    : Colors.grey[600],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Pcs Button
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedUnit = 'Pcs';
                                        });
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 10.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              _selectedUnit == 'Pcs'
                                                  ? Colors.white
                                                  : Colors.transparent,
                                          borderRadius: BorderRadius.circular(
                                            8.r,
                                          ),
                                        ),
                                        child: Text(
                                          'Pcs',
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.lexend(
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w600,
                                            color:
                                                _selectedUnit == 'Pcs'
                                                    ? Colors.grey[700]
                                                    : Colors.grey[600],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 16.h),

                  // Info message
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.red[700],
                          size: 18.sp,
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            'Item ini akan ditambahkan ke daftar restock hari ini. Pastikan jumlah sesuai dengan kapasitas penyimpanan.',
                            style: GoogleFonts.lexend(
                              fontSize: 11.sp,
                              color: Colors.red[700],
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20.h),

                  // Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _canAdd ? _handleAdd : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryRed,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey[300],
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        'Tambah ke Daftar Restock',
                        style: GoogleFonts.lexend(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
