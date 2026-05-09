import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/product_model.dart';
import '../widgets/product_list_card.dart';
import '../../widgets/owner_app_bar.dart';
import '../../widgets/owner_bottom_nav.dart';
import 'add_product_sheet.dart';
import 'edit_product_sheet.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  // Using the mock data
  final List<ProductCategory> _categories = mockProductCategories;

  void _showAddProductSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddProductSheet(),
    );
  }

  void _showEditProductSheet(ProductVariant variant) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditProductSheet(variant: variant),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const OwnerAppBar(
        title: 'Produk',
        unreadCount: 3,
      ),
      body: Stack(
        children: [
          // Content List
          ListView.builder(
            padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 100.h),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final category = _categories[index];
              return Padding(
                padding: EdgeInsets.only(bottom: 24.h),
                child: ProductCategoryCard(
                  category: category,
                  onEditVariant: _showEditProductSheet,
                ),
              );
            },
          ),
          
          // Floating Bottom Button
          Positioned(
            left: 24.w,
            right: 24.w,
            bottom: 24.h,
            child: ElevatedButton(
              onPressed: _showAddProductSheet,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB71C1C), // Red
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 4,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    padding: EdgeInsets.all(2.w),
                    child: Icon(
                      Icons.add, 
                      size: 16.sp, 
                      color: const Color(0xFFB71C1C),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'Tambah Produk',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Lexend',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const OwnerBottomNav(currentIndex: 4),
    );
  }
}
