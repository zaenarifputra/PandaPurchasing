import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../models/stock_model.dart';
import '../../../../providers/stock_provider.dart';
import '../../widgets/owner_app_bar.dart';
import '../../widgets/owner_bottom_nav.dart';

/// Screen untuk melihat semua kondisi stok
class AllStockScreen extends ConsumerWidget {
  const AllStockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stockItemsAsync = ref.watch(allStockItemsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F2),
      appBar: const OwnerAppBar(title: 'Kondisi Stok'),
      body: stockItemsAsync.when(
        data: (stockItems) {
          if (stockItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 64.sp,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'Belum ada data stok',
                    style: GoogleFonts.lexend(
                      fontSize: 16.sp,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          // Group by status
          final kritisItems =
              stockItems.where((item) => item.isCritical).toList();
          final menipisItems =
              stockItems
                  .where((item) => item.isLow && !item.isCritical)
                  .toList();
          final amanItems = stockItems.where((item) => item.isSafe).toList();

          return ListView(
            padding: EdgeInsets.all(16.w),
            children: [
              // Summary Cards
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      'Total Stok',
                      '${stockItems.length}',
                      Icons.inventory_2,
                      Colors.blue[700]!,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _buildSummaryCard(
                      'Menipis',
                      '${menipisItems.length}',
                      Icons.trending_down_rounded,
                      Colors.orange[700]!,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _buildSummaryCard(
                      'Kritis',
                      '${kritisItems.length}',
                      Icons.warning_amber_rounded,
                      Colors.red[700]!,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24.h),

              // Stok Kritis
              if (kritisItems.isNotEmpty) ...[
                _buildSectionHeader(
                  'Stok Kritis',
                  kritisItems.length,
                  Colors.red[700]!,
                ),
                SizedBox(height: 12.h),
                ...kritisItems.map((item) => _buildStockCard(item, Colors.red)),
                SizedBox(height: 24.h),
              ],

              // Stok Menipis
              if (menipisItems.isNotEmpty) ...[
                _buildSectionHeader(
                  'Stok Menipis',
                  menipisItems.length,
                  Colors.orange[700]!,
                ),
                SizedBox(height: 12.h),
                ...menipisItems.map(
                  (item) => _buildStockCard(item, Colors.orange),
                ),
                SizedBox(height: 24.h),
              ],

              // Stok Aman
              if (amanItems.isNotEmpty) ...[
                _buildSectionHeader(
                  'Stok Aman',
                  amanItems.length,
                  Colors.green[700]!,
                ),
                SizedBox(height: 12.h),
                ...amanItems.map((item) => _buildStockCard(item, Colors.green)),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error:
            (error, stack) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64.sp,
                    color: Colors.red[300],
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'Gagal memuat data',
                    style: GoogleFonts.lexend(
                      fontSize: 16.sp,
                      color: Colors.red[700],
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    error.toString(),
                    style: GoogleFonts.lexend(
                      fontSize: 12.sp,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
      ),
      bottomNavigationBar: const OwnerBottomNav(currentIndex: 0),
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32.sp),
          SizedBox(height: 8.h),
          Text(
            value,
            style: GoogleFonts.lexend(
              fontSize: 24.sp,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            title,
            style: GoogleFonts.lexend(fontSize: 12.sp, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, int count, Color color) {
    return Row(
      children: [
        Container(
          width: 4.w,
          height: 20.h,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2.r),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          title,
          style: GoogleFonts.lexend(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF201A1A),
          ),
        ),
        SizedBox(width: 8.w),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Text(
            '$count',
            style: GoogleFonts.lexend(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStockCard(StockItem item, MaterialColor statusColor) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: statusColor[50],
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              Icons.inventory_2,
              color: statusColor[700],
              size: 24.sp,
            ),
          ),
          SizedBox(width: 12.w),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: GoogleFonts.lexend(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF201A1A),
                  ),
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Text(
                      '${item.currentQuantity} ${item.unit.displayName}',
                      style: GoogleFonts.lexend(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: statusColor[700],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      '• Min: ${item.minThreshold}',
                      style: GoogleFonts.lexend(
                        fontSize: 11.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Status Badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: statusColor[50],
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Text(
              item.status.displayName,
              style: GoogleFonts.lexend(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: statusColor[700],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
