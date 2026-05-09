import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../models/restock_model.dart';

/// Card untuk menampilkan satu item riwayat restock
class RiwayatRestockCard extends StatelessWidget {
  final RestockHistory history;

  const RiwayatRestockCard({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    final isManual = history.sumberItem == 'manual';
    final formattedDate = DateFormat(
      'dd MMM yyyy, HH:mm',
      'id_ID',
    ).format(history.tanggal);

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
              color: isManual
                  ? const Color(0xFFFFF3E0)
                  : const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              isManual ? Icons.edit_note : Icons.inventory_2_outlined,
              color: isManual
                  ? const Color(0xFFE65100)
                  : const Color(0xFF2E7D32),
              size: 22.sp,
            ),
          ),
          SizedBox(width: 12.w),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        history.namaBahan,
                        style: GoogleFonts.lexend(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF201A1A),
                        ),
                      ),
                    ),
                    // Badge sumber item
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 7.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: isManual
                            ? const Color(0xFFFFF3E0)
                            : const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        isManual ? 'Manual' : 'Menu',
                        style: GoogleFonts.lexend(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w500,
                          color: isManual
                              ? const Color(0xFFE65100)
                              : const Color(0xFF2E7D32),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  formattedDate,
                  style: GoogleFonts.lexend(
                    fontSize: 11.sp,
                    color: const Color(0xFF534341),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Dicatat oleh: ${history.dicatatOleh}',
                  style: GoogleFonts.lexend(
                    fontSize: 11.sp,
                    color: const Color(0xFF534341),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),

          // Jumlah
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '+${history.jumlah}',
                style: GoogleFonts.lexend(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFB71C1C),
                ),
              ),
              Text(
                history.satuan,
                style: GoogleFonts.lexend(
                  fontSize: 11.sp,
                  color: const Color(0xFF534341),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
