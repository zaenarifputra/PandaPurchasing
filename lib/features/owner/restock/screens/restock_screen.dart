import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../models/restock_model.dart';
import '../../widgets/owner_bottom_nav.dart';
import '../../widgets/owner_app_bar.dart';
import '../widgets/restock_item_card.dart';
import '../widgets/riwayat_restock_card.dart';
import '../widgets/tambah_stok_baru_sheet.dart';
import '../../../../core/utils/dialog_utils.dart';

/// Layar Manajemen Restock
///
/// Menampilkan dua tab terpisah:
/// 1. Input Restock – daftar bahan baku dengan counter tambah/kurang
/// 2. Riwayat Restock – histori restock yang pernah dilakukan
class RestockScreen extends StatefulWidget {
  const RestockScreen({super.key});

  @override
  State<RestockScreen> createState() => _RestockScreenState();
}

class _RestockScreenState extends State<RestockScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // State tab aktif (0 = Input, 1 = Riwayat)
  int _activeTab = 0;

  // ScrollController for hiding bottom button on scroll
  final ScrollController _inputScrollController = ScrollController();
  bool _isButtonVisible = true;

  // Data bahan baku dengan counter – state dikelola di sini
  late List<RestockItem> _restockItems;
  final List<RestockHistory> _riwayatList = List.from(mockRestockHistory);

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
    // Inisialisasi dari mock data (jumlahRestock = 0 untuk semua)
    _restockItems = mockBahanBaku
        .map((item) => item.copyWith(jumlahRestock: 0))
        .toList();
    // Listen to scroll direction for hiding bottom button
    _inputScrollController.addListener(_onInputScroll);
  }

  void _onInputScroll() {
    if (_inputScrollController.position.userScrollDirection == ScrollDirection.reverse) {
      if (_isButtonVisible) {
        setState(() => _isButtonVisible = false);
      }
    } else if (_inputScrollController.position.userScrollDirection == ScrollDirection.forward) {
      if (!_isButtonVisible) {
        setState(() => _isButtonVisible = true);
      }
    }
  }

  @override
  void dispose() {
    _inputScrollController.removeListener(_onInputScroll);
    _inputScrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _switchTab(int index) {
    setState(() => _activeTab = index);
    _tabController.animateTo(index);
  }

  void _increment(int index) {
    setState(() => _restockItems[index].jumlahRestock++);
  }

  void _decrement(int index) {
    if (_restockItems[index].jumlahRestock > 0) {
      setState(() => _restockItems[index].jumlahRestock--);
    }
  }

  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text(
          'Hapus Item',
          style: GoogleFonts.lexend(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1E1E1E),
          ),
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus item ini dari daftar?',
          style: GoogleFonts.lexend(
            color: const Color(0xFF534341),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Batal',
              style: GoogleFonts.lexend(color: Colors.grey[600]),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              setState(() {
                _restockItems.removeAt(index);
              });
              AppDialogs.showStatusDialog(
                context,
                isSuccess: true,
                title: 'Dihapus',
                message: 'Item berhasil dihapus dari daftar.',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Text(
              'Hapus',
              style: GoogleFonts.lexend(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Logika utama tombol "Tambah Restock"
  // - Jika ada item terpilih (counter > 0) → tampilkan konfirmasi
  // - Jika tidak ada → tampilkan alert dan buka sheet tambah item
  // ============================================================
  void _openTambahRestock() {
    final selectedItems = _restockItems
        .where((item) => item.jumlahRestock > 0)
        .toList();

    if (selectedItems.isEmpty) {
      // ── Alert: belum ada item yang dipilih ──
      _showNoItemAlert();
      return;
    }

    // ── Konfirmasi sebelum submit ──
    _showKonfirmasiDialog(selectedItems);
  }

  /// Tampilkan alert jika user belum memilih item apapun
  void _showNoItemAlert() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.orange[700],
                  size: 36.sp,
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Belum Ada Item Dipilih',
                style: GoogleFonts.lexend(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF201A1A),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10.h),
              Text(
                'Tambahkan jumlah bahan baku yang ingin di-restock menggunakan tombol + pada daftar item, atau tambahkan item baru.',
                style: GoogleFonts.lexend(
                  fontSize: 13.sp,
                  color: const Color(0xFF534341),
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 22.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        side: BorderSide(color: Colors.grey[300]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        'Tutup',
                        style: GoogleFonts.lexend(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF534341),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        _openTambahStokBaruSheet();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryRed,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        'Tambah Item',
                        style: GoogleFonts.lexend(
                          fontSize: 14.sp,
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
  }

  /// Buka sheet Tambah Stok Baru (entry baru)
  void _openTambahStokBaruSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TambahStokBaruSheet(
        availableItems: mockBahanBaku,
        onTambahItem: (newItem) {
          _processRestockSingleItem(newItem);
        },
      ),
    );
  }

  /// Dialog konfirmasi sebelum submit restock
  void _showKonfirmasiDialog(List<RestockItem> selectedItems) {
    final totalUnits = selectedItems.fold(
      0,
      (sum, item) => sum + item.jumlahRestock,
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(22.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.inventory_2,
                  color: _primaryRed,
                  size: 32.sp,
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                'Konfirmasi Restock',
                style: GoogleFonts.lexend(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF201A1A),
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                '${selectedItems.length} item · $totalUnits unit total',
                style: GoogleFonts.lexend(
                  fontSize: 12.sp,
                  color: const Color(0xFF534341),
                ),
              ),
              SizedBox(height: 14.h),

              // Ringkasan item yang dipilih
              Container(
                constraints: BoxConstraints(maxHeight: 160.h),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.all(10.w),
                  itemCount: selectedItems.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    color: Colors.grey[200],
                  ),
                  itemBuilder: (_, i) {
                    final item = selectedItems[i];
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 7.h),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.nama,
                              style: GoogleFonts.lexend(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF201A1A),
                              ),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 3.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFEBEE),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Text(
                              '+${item.jumlahRestock} ${item.satuan}',
                              style: GoogleFonts.lexend(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: _primaryRed,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 18.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        side: BorderSide(color: Colors.grey[300]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        'Batal',
                        style: GoogleFonts.lexend(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF534341),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        _processRestockList(selectedItems);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryRed,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        'Konfirmasi',
                        style: GoogleFonts.lexend(
                          fontSize: 14.sp,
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
  }

  /// Proses satu item langsung ke riwayat (dipanggil dari sheet Tambah Stok Baru)
  void _processRestockSingleItem(RestockItem item) {
    final now = DateTime.now();
    final newHistory = RestockHistory(
      id: 'r${now.millisecondsSinceEpoch}_${item.id}',
      namaBahan: item.nama,
      jumlah: item.jumlahRestock > 0 ? item.jumlahRestock : 1,
      satuan: item.satuan,
      tanggal: now,
      dicatatOleh: 'Owner',
      sumberItem: item.isFromMenu ? 'menu' : 'manual',
    );

    setState(() {
      _riwayatList.insert(0, newHistory);
    });

    _showSuccessSnackbar('${item.nama} berhasil di-restock!');
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _switchTab(1);
    });
  }

  /// Proses beberapa item sekaligus (dari konfirmasi dialog)
  void _processRestockList(List<RestockItem> selectedItems) {
    final now = DateTime.now();
    final newHistories = selectedItems.map((item) {
      return RestockHistory(
        id: 'r${now.millisecondsSinceEpoch}_${item.id}',
        namaBahan: item.nama,
        jumlah: item.jumlahRestock,
        satuan: item.satuan,
        tanggal: now,
        dicatatOleh: 'Owner',
        sumberItem: item.isFromMenu ? 'menu' : 'manual',
      );
    }).toList();

    setState(() {
      _riwayatList.insertAll(0, newHistories);
      // Reset semua counter
      for (final item in _restockItems) {
        item.jumlahRestock = 0;
      }
      // Hapus item manual dari list
      _restockItems.removeWhere((item) => !item.isFromMenu);
    });

    _showSuccessSnackbar(
        '${selectedItems.length} item berhasil di-restock!');
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _switchTab(1);
    });
  }

  void _showSuccessSnackbar(String message) {
    AppDialogs.showStatusDialog(
      context,
      isSuccess: true,
      title: 'Berhasil',
      message: message,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFEF5F5),
      appBar: _buildAppBar(),
      body: TabBarView(
        controller: _tabController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildInputRestockTab(),
          _buildRiwayatRestockTab(),
        ],
      ),
      bottomNavigationBar: const OwnerBottomNav(currentIndex: 2),
    );
  }

  // ============================================================
  // AppBar menggunakan shared OwnerAppBar
  // ============================================================
  PreferredSizeWidget _buildAppBar() {
    return OwnerAppBar(
      title: 'Tambah Stok Bahan Baku',
      unreadCount: 1,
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
                        color: _activeTab == 0 ? _primaryRed : Colors.transparent,
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      child: Text(
                        'Input Restock',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.lexend(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: _activeTab == 0
                              ? Colors.white
                              : Colors.grey[600],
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
                        color: _activeTab == 1 ? _primaryRed : Colors.transparent,
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      child: Text(
                        'Riwayat Restock',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.lexend(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: _activeTab == 1
                              ? Colors.white
                              : Colors.grey[600],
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

  // ============================================================
  // TAB 1: INPUT RESTOCK
  // ============================================================
  Widget _buildInputRestockTab() {
    return Stack(
      children: [
        // List bahan baku
        ListView.builder(
          controller: _inputScrollController,
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 96.h),
          itemCount: _restockItems.length,
          itemBuilder: (context, index) {
            return RestockItemCard(
              item: _restockItems[index],
              onIncrement: () => _increment(index),
              onDecrement: () => _decrement(index),
              onDelete: () => _confirmDelete(index),
            );
          },
        ),

        // ── Bottom Action: SATU tombol "Tambah Restock" ──
        AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          bottom: _isButtonVisible ? 0 : -80.h,
          left: 0,
          right: 0,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: _isButtonVisible ? 1.0 : 0.0,
            child: Container(
              color: const Color(0xFFFEF5F5),
              padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 14.h),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _openTambahRestock,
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
  }

  // ============================================================
  // TAB 2: RIWAYAT RESTOCK
  // ============================================================
  Widget _buildRiwayatRestockTab() {
    if (_riwayatList.isEmpty) {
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
      itemCount: _riwayatList.length,
      itemBuilder: (context, index) {
        return RiwayatRestockCard(history: _riwayatList[index]);
      },
    );
  }
}
