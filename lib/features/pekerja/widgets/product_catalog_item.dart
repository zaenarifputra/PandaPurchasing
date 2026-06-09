import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../models/product_model.dart';

/// Widget item produk untuk halaman Katalog Produk (tab Produk).
/// Desain card dengan border merah muda dan shadow — konsisten dengan owner.
/// Berbeda dari owner: tidak ada tombol edit, ada badge status.
class ProductCatalogItem extends StatelessWidget {
  final Product product;

  const ProductCatalogItem({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: const Color(0xFFFFCDD2), // Light red border
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Info Product
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: GoogleFonts.lexend(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E1E1E),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  product.description,
                  style: GoogleFonts.lexend(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF757575),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  NumberFormat.currency(
                    locale: 'id',
                    symbol: 'Rp ',
                    decimalDigits: 0,
                  ).format(product.price),
                  style: GoogleFonts.lexend(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFB71C1C),
                  ),
                ),
              ],
            ),
          ),

          // Status badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: product.isAvailable
                  ? const Color(0xFFD1FAE5)
                  : const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  product.isAvailable ? Icons.check_circle : Icons.cancel,
                  size: 12.sp,
                  color: product.isAvailable
                      ? const Color(0xFF059669)
                      : const Color(0xFFEF4444),
                ),
                SizedBox(width: 4.w),
                Text(
                  product.isAvailable ? 'Tersedia' : 'Habis',
                  style: GoogleFonts.lexend(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: product.isAvailable
                        ? const Color(0xFF059669)
                        : const Color(0xFFEF4444),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
