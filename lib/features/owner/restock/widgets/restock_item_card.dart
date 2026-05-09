import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../models/restock_model.dart';

/// Card widget untuk menampilkan item bahan baku dengan counter restock
class RestockItemCard extends StatelessWidget {
  final RestockItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const RestockItemCard({
    super.key,
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
  });

  StokStatus _getStokStatus() {
    if (item.sisaStok <= 10) return StokStatus.kritis;
    if (item.sisaStok <= 20) return StokStatus.menipis;
    return StokStatus.aman;
  }

  @override
  Widget build(BuildContext context) {
    final status = _getStokStatus();

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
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
              color: const Color(0xFFFFEBEE),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              color: const Color(0xFFB71C1C),
              size: 22.sp,
            ),
          ),
          SizedBox(width: 12.w),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nama,
                  style: GoogleFonts.lexend(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF201A1A),
                  ),
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: status.bgColor,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        'Sisa: ${item.sisaStok % 1 == 0 ? item.sisaStok.toInt() : item.sisaStok} ${item.satuan}',
                        style: GoogleFonts.lexend(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: status.color,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Counter
          Row(
            children: [
              // Minus button
              GestureDetector(
                onTap: item.jumlahRestock > 0 ? onDecrement : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 32.w,
                  height: 32.w,
                  decoration: BoxDecoration(
                    color: item.jumlahRestock > 0
                        ? const Color(0xFFEEEEEE)
                        : const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(
                    Icons.remove,
                    size: 16.sp,
                    color: item.jumlahRestock > 0
                        ? const Color(0xFF534341)
                        : const Color(0xFFBDBDBD),
                  ),
                ),
              ),
              SizedBox(width: 10.w),

              // Quantity
              SizedBox(
                width: 28.w,
                child: Text(
                  '${item.jumlahRestock}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.lexend(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: item.jumlahRestock > 0
                        ? const Color(0xFFB71C1C)
                        : const Color(0xFF201A1A),
                  ),
                ),
              ),
              SizedBox(width: 10.w),

              // Plus button
              GestureDetector(
                onTap: onIncrement,
                child: Container(
                  width: 32.w,
                  height: 32.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB71C1C),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(Icons.add, size: 16.sp, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
