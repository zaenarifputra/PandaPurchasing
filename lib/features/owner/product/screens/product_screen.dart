import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../models/product_model.dart';
import '../../../../mock/data/product_mock_data.dart';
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

  // ScrollController to detect scroll direction for hiding button
  final ScrollController _scrollController = ScrollController();
  bool _isButtonVisible = true;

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
    if (_scrollController.position.userScrollDirection ==
        ScrollDirection.reverse) {
      if (_isButtonVisible) {
        setState(() => _isButtonVisible = false);
      }
    } else if (_scrollController.position.userScrollDirection ==
        ScrollDirection.forward) {
      if (!_isButtonVisible) {
        setState(() => _isButtonVisible = true);
      }
    }
  }

  void _showAddProductSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddProductSheet(),
    );
  }

  void _showEditProductSheet(Product product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditProductSheet(product: product),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const OwnerAppBar(title: 'Produk', unreadCount: 3),
      body: Stack(
        children: [
          // Content List
          ListView.builder(
            controller: _scrollController,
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

          // Floating Bottom Button — hide on scroll down
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            left: 24.w,
            right: 24.w,
            bottom: _isButtonVisible ? 24.h : -80.h,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: _isButtonVisible ? 1.0 : 0.0,
              child: ElevatedButton(
                onPressed: _showAddProductSheet,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB71C1C),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 6,
                  shadowColor: const Color(0xFFB71C1C).withValues(alpha: 0.4),
                ),
                child: Text(
                  'Tambah Produk',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Lexend',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const OwnerBottomNav(currentIndex: 4),
    );
  }
}
