import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../models/product_model.dart';

class ProductCategoryCard extends StatelessWidget {
  final ProductCategory category;
  final Function(Product) onEditVariant; // Changed from ProductVariant
  final VoidCallback? onEditCategory;
  final VoidCallback? onDeleteCategory;

  const ProductCategoryCard({
    super.key,
    required this.category,
    required this.onEditVariant,
    required this.onEditCategory,
    required this.onDeleteCategory,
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
                '${category.products.length} Produk', // Changed from variants
                style: GoogleFonts.lexend(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFE53935), // Red
                ),
              ),
            ),
            const Spacer(),
            if (onEditCategory != null) ...[
              _CategoryIconButton(
                icon: Icons.edit_outlined,
                onTap: onEditCategory!,
              ),
              SizedBox(width: 8.w),
            ],
            if (onDeleteCategory != null)
              _CategoryIconButton(
                icon: Icons.delete_outline,
                onTap: onDeleteCategory!,
                color: const Color(0xFFB71C1C),
              ),
          ],
        ),
        SizedBox(height: 12.h),
        // List Produk (changed from variants)
        ...category.products.map((product) {
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: ProductVariantCard(
              product: product, // Changed from variant
              onEdit: () => onEditVariant(product),
            ),
          );
        }),
      ],
    );
  }
}

class _CategoryIconButton extends StatelessWidget {
  const _CategoryIconButton({
    required this.icon,
    required this.onTap,
    this.color = const Color(0xFF757575),
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32.w,
        height: 32.w,
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Icon(icon, color: color, size: 18.sp),
      ),
    );
  }
}

class ProductVariantCard extends StatelessWidget {
  final Product product; // Changed from ProductVariant
  final VoidCallback onEdit;

  const ProductVariantCard({
    super.key,
    required this.product, // Changed from variant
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
              child: const Icon(Icons.edit, color: Color(0xFF757575), size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
