import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/product_model.dart';

class ProductCategoryCard extends StatelessWidget {
  final ProductCategory category;
  final Function(ProductVariant) onEditVariant;

  const ProductCategoryCard({
    super.key,
    required this.category,
    required this.onEditVariant,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Category
        Row(
          children: [
            Text(
              category.name,
              style: GoogleFonts.lexend(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E1E1E),
              ),
            ),
            SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE5E5),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                '${category.variants.length} Varian',
                style: GoogleFonts.lexend(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFE53935), // Red
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        // List Varian
        ...category.variants.map((variant) {
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: ProductVariantCard(
              variant: variant,
              onEdit: () => onEditVariant(variant),
            ),
          );
        }),
      ],
    );
  }
}

class ProductVariantCard extends StatelessWidget {
  final ProductVariant variant;
  final VoidCallback onEdit;

  const ProductVariantCard({
    super.key,
    required this.variant,
    required this.onEdit,
  });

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
          // Info Variant
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  variant.name,
                  style: GoogleFonts.lexend(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E1E1E),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  variant.description,
                  style: GoogleFonts.lexend(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF757575),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(variant.price),
                  style: GoogleFonts.lexend(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFB71C1C), // Darker red for price
                  ),
                ),
              ],
            ),
          ),
          
          // Edit Button
          GestureDetector(
            onTap: onEdit,
            child: Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: const Icon(
                Icons.edit,
                color: Color(0xFF757575),
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
