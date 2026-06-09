import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/utils/dialog_utils.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../models/stock_model.dart';
import '../../../../providers/stock_provider.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../providers/repository_providers.dart';
import '../../../../data/services/app_notification_service.dart';
import '../../widgets/owner_app_bar.dart';
import '../../widgets/owner_bottom_nav.dart';
import '../widgets/tambah_stok_rusak_dialog.dart';

class StokRusakScreen extends ConsumerStatefulWidget {
  const StokRusakScreen({super.key});

  @override
  ConsumerState<StokRusakScreen> createState() => _StokRusakScreenState();
}

class _StokRusakScreenState extends ConsumerState<StokRusakScreen> {
  String _activeFilter = 'Semua';
  final List<String> _filters = [
    'Semua',
    'Kadaluarsa',
    'Pecah/Rusak',
    'Lainnya',
  ];

  // ScrollController to detect scroll direction for hiding FAB
  final ScrollController _scrollController = ScrollController();
  bool _isFabVisible = true;
  RealtimeChannel? _damagedStockChannel;
  DateTime? _selectedFilterDate;
  bool _isSelectingDamagedHistory = false;
  bool _isDeletingDamagedHistory = false;
  final Set<String> _selectedDamagedIds = {};

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _listenForDamagedStockChanges();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _damagedStockChannel?.unsubscribe();
    super.dispose();
  }

  void _listenForDamagedStockChanges() {
    final channelName = 'owner_stok_rusak_${identityHashCode(this)}';
    _damagedStockChannel =
        Supabase.instance.client
            .channel(channelName)
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'stok_rusak',
              callback: (_) {
                if (!mounted) return;
                ref.invalidate(damagedStockReportsProvider);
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
      if (_isFabVisible) {
        setState(() => _isFabVisible = false);
      }
    } else if (_scrollController.position.userScrollDirection ==
        ScrollDirection.forward) {
      if (!_isFabVisible) {
        setState(() => _isFabVisible = true);
      }
    }
  }

  List<DamagedStock> _filterData(List<DamagedStock> data) {
    var filtered = data;

    if (_activeFilter == 'Kadaluarsa') {
      filtered =
          filtered
              .where((e) => e.category == DamageCategory.kadaluarsa)
              .toList();
    } else if (_activeFilter == 'Pecah/Rusak') {
      filtered =
          filtered
              .where(
                (e) =>
                    e.category == DamageCategory.pecah ||
                    e.category == DamageCategory.rusak,
              )
              .toList();
    } else if (_activeFilter == 'Lainnya') {
      filtered =
          filtered
              .where(
                (e) =>
                    e.category != DamageCategory.kadaluarsa &&
                    e.category != DamageCategory.pecah &&
                    e.category != DamageCategory.rusak,
              )
              .toList();
    }

    final date = _selectedFilterDate;
    if (date != null) {
      filtered =
          filtered.where((e) {
            final itemDate = e.reportDate;
            return itemDate.year == date.year &&
                itemDate.month == date.month &&
                itemDate.day == date.day;
          }).toList();
    }

    return filtered;
  }

  Future<void> _pickFilterDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedFilterDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      helpText: 'Filter Tanggal',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder:
          (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: Theme.of(
                context,
              ).colorScheme.copyWith(primary: const Color(0xFFB71C1C)),
            ),
            child: child!,
          ),
    );

    if (picked == null || !mounted) return;
    setState(() {
      _selectedFilterDate = picked;
      _isSelectingDamagedHistory = false;
      _selectedDamagedIds.clear();
    });
  }

  void _clearDateFilter() {
    setState(() {
      _selectedFilterDate = null;
      _isSelectingDamagedHistory = false;
      _selectedDamagedIds.clear();
    });
  }

  void _toggleSelectionMode() {
    setState(() {
      _isSelectingDamagedHistory = !_isSelectingDamagedHistory;
      _selectedDamagedIds.clear();
    });
  }

  void _toggleDamagedSelection(String id) {
    if (!_isSelectingDamagedHistory || _isDeletingDamagedHistory) return;

    setState(() {
      if (_selectedDamagedIds.contains(id)) {
        _selectedDamagedIds.remove(id);
      } else {
        _selectedDamagedIds.add(id);
      }
    });
  }

  void _selectAllDamaged(List<DamagedStock> items) {
    setState(() {
      _selectedDamagedIds
        ..clear()
        ..addAll(items.map((item) => item.id));
    });
  }

  Future<void> _showAddDialog() async {
    var saved = false;
    String? savedMessage;

    await showDialog(
      context: context,
      barrierDismissible: true,
      builder:
          (context) => TambahStokRusakDialog(
            onSubmit: (
              stockItemId,
              stockItemName,
              quantity,
              unit,
              category,
              notes,
            ) async {
              try {
                final currentUser = ref.read(currentUserProvider);
                final stockRepository = ref.read(stockRepositoryProvider);

                final damagedStock = DamagedStock(
                  id: '',
                  stockItemId: stockItemId,
                  stockItemName: stockItemName,
                  quantity: quantity,
                  unit: unit,
                  category: category,
                  notes: notes,
                  reportDate: DateTime.now(),
                  reportedBy: currentUser?.id ?? '',
                  reportedByName: currentUser?.namaLengkap ?? 'Unknown',
                );

                await stockRepository.addDamagedStock(damagedStock);

                // Create notification for database
                await AppNotificationService().createNotification(
                  type: 'stok_rusak',
                  title: 'Laporan Stok Rusak',
                  message: '${damagedStock.stockItemName} -${damagedStock.quantity} ${damagedStock.unit.displayName} dicatat oleh ${currentUser?.namaLengkap ?? 'Unknown'}.',
                  sourceTable: 'stok_rusak',
                  sourceId: damagedStock.stockItemId,
                );

                // Refresh
                ref.invalidate(damagedStockReportsProvider);
                ref.invalidate(allStockItemsProvider);

                if (mounted) {
                  saved = true;
                  savedMessage =
                      '$stockItemName -$quantity ${unit.displayName} berhasil dicatat.';
                }
              } catch (e) {
                if (mounted) {
                  await AppDialogs.showStatusDialog(
                    this.context,
                    isSuccess: false,
                    title: 'Gagal Menyimpan',
                    message: 'Gagal menyimpan: $e',
                  );
                }
                rethrow;
              }
            },
          ),
    );

    if (!mounted || !saved) return;
    await AppDialogs.showStatusDialog(
      context,
      isSuccess: true,
      title: 'Stok Rusak Tercatat',
      message: savedMessage ?? 'Stok rusak berhasil dicatat.',
    );
  }

  Future<void> _deleteDamagedHistories(
    List<DamagedStock> items, {
    required bool isFilteredDelete,
  }) async {
    if (items.isEmpty || _isDeletingDamagedHistory) return;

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
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFEBEE),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.delete_forever_rounded,
                      color: const Color(0xFFB71C1C),
                      size: 40.sp,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    items.length == 1
                        ? 'Hapus Riwayat Stok Rusak?'
                        : 'Hapus ${items.length} Riwayat Stok Rusak?',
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
                        ? '${items.first.stockItemName} -${items.first.quantity} ${items.first.unit.displayName}\nHanya riwayat yang dihapus. Stok tidak berubah.'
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
                            backgroundColor: const Color(0xFFB71C1C),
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

    setState(() => _isDeletingDamagedHistory = true);
    try {
      final repository = ref.read(stockRepositoryProvider);
      for (final item in items) {
        await repository.deleteDamagedStock(item.id);
      }

      ref.invalidate(damagedStockReportsProvider);

      if (mounted) {
        setState(() {
          _isDeletingDamagedHistory = false;
          _isSelectingDamagedHistory = false;
          _selectedDamagedIds.clear();
        });
        await AppDialogs.showStatusDialog(
          context,
          isSuccess: true,
          title: 'Berhasil',
          message:
              items.length == 1
                  ? 'Riwayat stok rusak berhasil dihapus.'
                  : '${items.length} riwayat stok rusak berhasil dihapus.',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isDeletingDamagedHistory = false);
        await AppDialogs.showStatusDialog(
          context,
          isSuccess: false,
          title: 'Gagal Menghapus',
          message: 'Gagal menghapus stok rusak: ${e.toString()}',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final damagedStockAsync = ref.watch(damagedStockReportsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F2),
      appBar: const OwnerAppBar(title: 'Stok Rusak'),
      body: Column(
        children: [
          // Header Section
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Riwayat Stok Rusak',
                  style: AppTextStyles.heading1.copyWith(fontSize: 20.sp),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Pantau dan kelola inventaris yang rusak atau tidak layak pakai.',
                  style: GoogleFonts.lexend(
                    fontSize: 13.sp,
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 12.h),
                // Total Card
                damagedStockAsync.when(
                  data: (data) => _buildTotalCard(data.length),
                  loading: () => _buildTotalCard(0),
                  error: (_, __) => _buildTotalCard(0),
                ),
              ],
            ),
          ),

          // Filter Chips
          SizedBox(height: 12.h),
          SizedBox(
            height: 36.h,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (context, index) => SizedBox(width: 8.w),
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isActive = _activeFilter == filter;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _activeFilter = filter;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 7.h,
                    ),
                    decoration: BoxDecoration(
                      color: isActive ? const Color(0xFFB71C1C) : Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color:
                            isActive
                                ? const Color(0xFFB71C1C)
                                : Colors.grey[300]!,
                        width: 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      filter,
                      style: GoogleFonts.lexend(
                        fontSize: 13.sp,
                        fontWeight:
                            isActive ? FontWeight.w600 : FontWeight.w400,
                        color: isActive ? Colors.white : Colors.grey[700],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 12.h),

          damagedStockAsync.when(
            data: (allData) => _buildHistoryActions(_filterData(allData)),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          SizedBox(height: 8.h),

          // List Stok Rusak from Supabase
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(damagedStockReportsProvider);
              },
              color: const Color(0xFFB71C1C),
              child: damagedStockAsync.when(
                data: (allData) {
                  final filteredData = _filterData(allData);
                  if (filteredData.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 48.sp,
                            color: Colors.grey[400],
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            'Belum ada data stok rusak.',
                            style: GoogleFonts.lexend(
                              fontSize: 14.sp,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 80.h),
                    itemCount: filteredData.length,
                    itemBuilder: (context, index) {
                      final item = filteredData[index];
                      return _buildDamagedStockCard(
                        item,
                        isSelected: _selectedDamagedIds.contains(item.id),
                      );
                    },
                  );
                },
                loading:
                    () => const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFB71C1C),
                      ),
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
                            'Gagal memuat data',
                            style: GoogleFonts.lexend(
                              fontSize: 14.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                          TextButton(
                            onPressed:
                                () =>
                                    ref.invalidate(damagedStockReportsProvider),
                            child: Text(
                              'Coba Lagi',
                              style: GoogleFonts.lexend(
                                color: const Color(0xFFB71C1C),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: AnimatedSlide(
        duration: const Duration(milliseconds: 300),
        offset:
            _isFabVisible && !_isSelectingDamagedHistory
                ? Offset.zero
                : const Offset(0, 2),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 300),
          opacity: _isFabVisible && !_isSelectingDamagedHistory ? 1.0 : 0.0,
          child: FloatingActionButton(
            onPressed: _isSelectingDamagedHistory ? null : _showAddDialog,
            backgroundColor: const Color(0xFFB71C1C),
            elevation: 6,
            shape: const CircleBorder(),
            child: const Icon(Icons.add, color: Colors.white, size: 28),
          ),
        ),
      ),
      bottomNavigationBar: const OwnerBottomNav(currentIndex: 3),
    );
  }

  Widget _buildHistoryActions(List<DamagedStock> filteredData) {
    final selectedItems =
        filteredData
            .where((item) => _selectedDamagedIds.contains(item.id))
            .toList();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isDeletingDamagedHistory ? null : _pickFilterDate,
                  icon: Icon(Icons.calendar_today_outlined, size: 16.sp),
                  label: Text(
                    _selectedFilterDate == null
                        ? 'Filter Tanggal'
                        : _formatDateFilter(_selectedFilterDate!),
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF534341),
                    side: BorderSide(color: Colors.grey[300]!),
                    padding: EdgeInsets.symmetric(vertical: 11.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    textStyle: GoogleFonts.lexend(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (_selectedFilterDate != null) ...[
                SizedBox(width: 8.w),
                SizedBox(
                  width: 42.w,
                  height: 42.h,
                  child: IconButton(
                    onPressed:
                        _isDeletingDamagedHistory ? null : _clearDateFilter,
                    icon: Icon(Icons.close_rounded, size: 18.sp),
                    color: const Color(0xFFB71C1C),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFFFEBEE),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ),
              ],
              SizedBox(width: 8.w),
              OutlinedButton(
                onPressed:
                    filteredData.isEmpty || _isDeletingDamagedHistory
                        ? null
                        : _toggleSelectionMode,
                style: OutlinedButton.styleFrom(
                  foregroundColor:
                      _isSelectingDamagedHistory
                          ? const Color(0xFFB71C1C)
                          : const Color(0xFF534341),
                  side: BorderSide(
                    color:
                        _isSelectingDamagedHistory
                            ? const Color(0xFFB71C1C)
                            : Colors.grey[300]!,
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 11.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  _isSelectingDamagedHistory ? 'Batal' : 'Pilih',
                  style: GoogleFonts.lexend(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              ElevatedButton(
                onPressed:
                    filteredData.isEmpty || _isDeletingDamagedHistory
                        ? null
                        : () => _deleteDamagedHistories(
                          filteredData,
                          isFilteredDelete: true,
                        ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB71C1C),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 11.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  _selectedFilterDate == null && _activeFilter == 'Semua'
                      ? 'Hapus Semua'
                      : 'Hapus Filter',
                  style: GoogleFonts.lexend(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (_isSelectingDamagedHistory) ...[
            SizedBox(height: 8.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.red.shade100),
              ),
              child: Row(
                children: [
                  Text(
                    '${_selectedDamagedIds.length} dipilih',
                    style: GoogleFonts.lexend(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF201A1A),
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed:
                        filteredData.isEmpty
                            ? null
                            : () => _selectAllDamaged(filteredData),
                    child: Text(
                      'Pilih Semua',
                      style: GoogleFonts.lexend(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFB71C1C),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed:
                        _selectedDamagedIds.isEmpty
                            ? null
                            : () => setState(_selectedDamagedIds.clear),
                    child: Text(
                      'Kosongkan',
                      style: GoogleFonts.lexend(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed:
                        selectedItems.isEmpty || _isDeletingDamagedHistory
                            ? null
                            : () => _deleteDamagedHistories(
                              selectedItems,
                              isFilteredDelete: false,
                            ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB71C1C),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    child:
                        _isDeletingDamagedHistory
                            ? SizedBox(
                              width: 14.w,
                              height: 14.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                            : Text(
                              'Hapus',
                              style: GoogleFonts.lexend(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTotalCard(int total) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.red.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  Icons.warning_amber_rounded,
                  color: const Color(0xFFB71C1C),
                  size: 18.sp,
                ),
              ),
              SizedBox(width: 10.w),
              Text(
                'TOTAL RUSAK',
                style: GoogleFonts.lexend(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$total',
                style: GoogleFonts.lexend(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFB71C1C),
                ),
              ),
              SizedBox(width: 4.w),
              Text(
                'item',
                style: GoogleFonts.lexend(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDamagedStockCard(DamagedStock item, {required bool isSelected}) {
    final categoryLabel = _getCategoryLabel(item.category);
    final categoryColor = _getCategoryColor(item.category);

    return InkWell(
      onTap:
          _isSelectingDamagedHistory
              ? () => _toggleDamagedSelection(item.id)
              : null,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF1F1) : Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? const Color(0xFFB71C1C) : Colors.grey[200]!,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_isSelectingDamagedHistory) ...[
                  Icon(
                    isSelected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color:
                        isSelected ? const Color(0xFFB71C1C) : Colors.grey[400],
                    size: 20.sp,
                  ),
                  SizedBox(width: 8.w),
                ],
                Expanded(
                  child: Text(
                    item.stockItemName,
                    style: GoogleFonts.lexend(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF201A1A),
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: categoryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    categoryLabel,
                    style: GoogleFonts.lexend(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                      color: categoryColor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 14.sp,
                  color: Colors.grey[500],
                ),
                SizedBox(width: 6.w),
                Text(
                  '${item.quantity} ${item.unit.displayName}',
                  style: GoogleFonts.lexend(
                    fontSize: 12.sp,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(width: 16.w),
                Icon(
                  Icons.calendar_today_outlined,
                  size: 14.sp,
                  color: Colors.grey[500],
                ),
                SizedBox(width: 6.w),
                Text(
                  _formatDate(item.reportDate),
                  style: GoogleFonts.lexend(
                    fontSize: 12.sp,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            if (item.notes != null && item.notes!.isNotEmpty) ...[
              SizedBox(height: 8.h),
              Text(
                item.notes!,
                style: GoogleFonts.lexend(
                  fontSize: 12.sp,
                  color: Colors.grey[500],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getCategoryLabel(DamageCategory category) {
    switch (category) {
      case DamageCategory.kadaluarsa:
        return 'KADALUARSA';
      case DamageCategory.pecah:
      case DamageCategory.rusak:
        return 'RUSAK';
      case DamageCategory.tumpah:
        return 'TUMPAH';
      case DamageCategory.lainnya:
        return 'LAINNYA';
    }
  }

  Color _getCategoryColor(DamageCategory category) {
    switch (category) {
      case DamageCategory.kadaluarsa:
        return Colors.orange[700]!;
      case DamageCategory.pecah:
      case DamageCategory.rusak:
        return Colors.red[700]!;
      case DamageCategory.tumpah:
        return Colors.blue[700]!;
      case DamageCategory.lainnya:
        return Colors.grey[600]!;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Hari ini';
    if (diff.inDays == 1) return 'Kemarin';
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDateFilter(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}
