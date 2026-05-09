import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../models/restock_model.dart';

class RestockItemCard extends StatelessWidget {
  final RestockItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onDelete;

  const RestockItemCard({
    super.key,
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Info (Left)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nama,
                  style: GoogleFonts.lexend(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E1E1E),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Sisa: ${item.sisaStok % 1 == 0 ? item.sisaStok.toInt() : item.sisaStok} ${item.satuan}',
                  style: GoogleFonts.lexend(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF1E1E1E),
                  ),
                ),
              ],
            ),
          ),
          
          // Counter (Right)
          Container(
            height: 36.h,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[200]!),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Minus button
                InkWell(
                  onTap: item.jumlahRestock > 0 ? onDecrement : null,
                  borderRadius: BorderRadius.horizontal(left: Radius.circular(8.r)),
                  splashColor: const Color(0xFFB71C1C).withValues(alpha: 0.1),
                  highlightColor: const Color(0xFFB71C1C).withValues(alpha: 0.05),
                  child: Container(
                    width: 32.w,
                    alignment: Alignment.center,
                    child: Text(
                      '-',
                      style: GoogleFonts.lexend(
                        fontSize: 16.sp,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                
                // Quantity
                Container(
                  width: 32.w,
                  alignment: Alignment.center,
                  child: Text(
                    '${item.jumlahRestock}',
                    style: GoogleFonts.lexend(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                ),
                
                // Plus button
                InkWell(
                  onTap: onIncrement,
                  borderRadius: BorderRadius.horizontal(right: Radius.circular(8.r)),
                  splashColor: const Color(0xFFB71C1C).withValues(alpha: 0.1),
                  highlightColor: const Color(0xFFB71C1C).withValues(alpha: 0.05),
                  child: Container(
                    width: 32.w,
                    alignment: Alignment.center,
                    child: Text(
                      '+',
                      style: GoogleFonts.lexend(
                        fontSize: 16.sp,
                        color: const Color(0xFFB71C1C),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 16.w),
          
          // Delete Icon
          GestureDetector(
            onTap: onDelete,
            child: Icon(
              Icons.delete_outline,
              color: Colors.black,
              size: 20.sp,
            ),
          ),
        ],
      ),
    );
  }
}
