import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/stok_rusak_model.dart';
import '../../../../core/theme/app_text_styles.dart';

class StokRusakCard extends StatelessWidget {
  final StokRusakItem item;

  const StokRusakCard({super.key, required this.item});

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final itemDate = DateTime(date.year, date.month, date.day);

    if (itemDate == DateTime(now.year, now.month, now.day)) {
      return 'Hari ini, ${DateFormat('HH:mm').format(date)}';
    } else if (itemDate == yesterday) {
      return 'Kemarin, ${DateFormat('HH:mm').format(date)}';
    } else {
      return DateFormat('dd MMM, HH:mm').format(date);
    }
  }

  Color _getCategoryColor(String kategori) {
    switch (kategori.toUpperCase()) {
      case 'KADALUARSA':
        return const Color(0xFFB71C1C);
      case 'PECAH':
        return const Color(0xFFE65100);
      case 'TUMPAH':
        return const Color(0xFF0D47A1);
      default:
        return Colors.grey[700]!;
    }
  }

  Color _getCategoryBgColor(String kategori) {
    switch (kategori.toUpperCase()) {
      case 'KADALUARSA':
        return const Color(0xFFFFEBEE);
      case 'PECAH':
        return const Color(0xFFFFF3E0);
      case 'TUMPAH':
        return const Color(0xFFE3F2FD);
      default:
        return Colors.grey[200]!;
    }
  }

  IconData _getCategoryIcon(String kategori) {
    switch (kategori.toUpperCase()) {
      case 'KADALUARSA':
        return Icons.schedule;
      case 'PECAH':
        return Icons.broken_image_outlined;
      case 'TUMPAH':
        return Icons.water_drop_outlined;
      default:
        return Icons.error_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.red.shade50, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.nama,
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      'ID: ${item.id}',
                      style: GoogleFonts.lexend(
                        fontSize: 11.sp,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: _getCategoryBgColor(item.kategori),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getCategoryIcon(item.kategori),
                      size: 12.sp,
                      color: _getCategoryColor(item.kategori),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      item.kategori.toUpperCase(),
                      style: GoogleFonts.lexend(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w700,
                        color: _getCategoryColor(item.kategori),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 15.sp,
                      color: Colors.grey[600],
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      '${item.jumlah} ${item.satuan}',
                      style: GoogleFonts.lexend(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 13.sp,
                      color: Colors.grey[500],
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      _formatDate(item.tanggal),
                      style: GoogleFonts.lexend(
                        fontSize: 11.sp,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
