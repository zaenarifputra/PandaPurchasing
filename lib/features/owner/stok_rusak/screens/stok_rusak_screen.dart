import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../widgets/owner_app_bar.dart';
import '../../widgets/owner_bottom_nav.dart';
import '../models/stok_rusak_model.dart';
import '../widgets/stok_rusak_card.dart';
import '../widgets/tambah_stok_rusak_dialog.dart';

class StokRusakScreen extends StatefulWidget {
  const StokRusakScreen({super.key});

  @override
  State<StokRusakScreen> createState() => _StokRusakScreenState();
}

class _StokRusakScreenState extends State<StokRusakScreen> {
  String _activeFilter = 'Semua';
  final List<String> _filters = ['Semua', 'Kadaluarsa', 'Pecah/Rusak', 'Lainnya'];

  // ScrollController to detect scroll direction for hiding FAB
  final ScrollController _scrollController = ScrollController();
  bool _isFabVisible = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.userScrollDirection == ScrollDirection.reverse) {
      // Scrolling down → hide FAB
      if (_isFabVisible) {
        setState(() => _isFabVisible = false);
      }
    } else if (_scrollController.position.userScrollDirection == ScrollDirection.forward) {
      // Scrolling up → show FAB
      if (!_isFabVisible) {
        setState(() => _isFabVisible = true);
      }
    }
  }

  List<StokRusakItem> get _filteredData {
    if (_activeFilter == 'Semua') {
      return mockStokRusakData;
    } else if (_activeFilter == 'Pecah/Rusak') {
      return mockStokRusakData
          .where((e) => e.kategori == 'PECAH' || e.kategori == 'TUMPAH')
          .toList();
    } else {
      return mockStokRusakData
          .where((e) => e.kategori.toUpperCase() == _activeFilter.toUpperCase())
          .toList();
    }
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => const TambahStokRusakDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFEF5F5),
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
                Container(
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
                            '${mockStokRusakData.length}',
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
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 7.h),
                    decoration: BoxDecoration(
                      color: isActive ? const Color(0xFFB71C1C) : Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: isActive ? const Color(0xFFB71C1C) : Colors.grey[300]!,
                        width: 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      filter,
                      style: GoogleFonts.lexend(
                        fontSize: 13.sp,
                        fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                        color: isActive ? Colors.white : Colors.grey[700],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 12.h),

          // List Stok Rusak
          Expanded(
            child: _filteredData.isEmpty
                ? Center(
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
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 80.h),
                    itemCount: _filteredData.length,
                    itemBuilder: (context, index) {
                      return StokRusakCard(item: _filteredData[index]);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: AnimatedSlide(
        duration: const Duration(milliseconds: 300),
        offset: _isFabVisible ? Offset.zero : const Offset(0, 2),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 300),
          opacity: _isFabVisible ? 1.0 : 0.0,
          child: FloatingActionButton(
            onPressed: _showAddDialog,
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
}
