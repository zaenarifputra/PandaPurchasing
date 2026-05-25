import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/utils/dialog_utils.dart';
import '../../../../models/product_model.dart';
import '../../../../providers/product_provider.dart';
import '../../../../providers/stock_provider.dart';
import '../widgets/product_list_card.dart';
import '../../widgets/owner_app_bar.dart';
import '../../widgets/owner_bottom_nav.dart';
import 'add_product_sheet.dart';
import 'edit_product_sheet.dart';

class ProductScreen extends ConsumerStatefulWidget {
  const ProductScreen({super.key});

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  // ScrollController to detect scroll direction for hiding button
  final ScrollController _scrollController = ScrollController();
  bool _isButtonVisible = true;
  RealtimeChannel? _productChannel;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _listenForProductChanges();
  }

  @override
  void dispose() {
    _productChannel?.unsubscribe();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _listenForProductChanges() {
    final channelName = 'owner_products_${identityHashCode(this)}';
    _productChannel =
        Supabase.instance.client
            .channel(channelName)
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'produk',
              callback: (_) {
                if (!mounted) return;
                ref.invalidate(productsProvider);
                ref.invalidate(productsByCategoryProvider);
                ref.invalidate(filteredProductsProvider);
                ref.invalidate(allStockItemsProvider);
                ref.invalidate(criticalStockItemsProvider);
                ref.invalidate(lowStockItemsProvider);
              },
            )
            .subscribe();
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
    ).then((result) {
      if (!mounted) return;
      ref.invalidate(productsProvider);
      ref.invalidate(productsByCategoryProvider);
      ref.invalidate(filteredProductsProvider);
      ref.invalidate(allStockItemsProvider);
      ref.invalidate(criticalStockItemsProvider);
      ref.invalidate(lowStockItemsProvider);
      if (result is String) {
        AppDialogs.showStatusDialog(
          context,
          isSuccess: true,
          title: 'Berhasil',
          message: result,
        );
      }
    });
  }

  List<ProductCategory> _buildCategories(List<Product> products) {
    final grouped = <String, List<Product>>{};

    for (final product in products) {
      grouped.putIfAbsent(product.categoryId, () => []).add(product);
    }

    final categories =
        grouped.entries.map((entry) {
          final productsInCategory = [...entry.value]
            ..sort((a, b) => a.name.compareTo(b.name));
          final categoryName =
              productsInCategory.isNotEmpty
                  ? productsInCategory.first.categoryName
                  : entry.key;

          return ProductCategory(
            id: entry.key,
            name: categoryName.replaceFirst('Dimsum ', ''),
            products: productsInCategory,
          );
        }).toList();

    const categoryOrder = ['mix', 'kukus_kecil', 'kukus_besar', 'mentai'];
    categories.sort((a, b) {
      final aIndex = categoryOrder.indexOf(a.id);
      final bIndex = categoryOrder.indexOf(b.id);
      if (aIndex == -1 && bIndex == -1) return a.name.compareTo(b.name);
      if (aIndex == -1) return 1;
      if (bIndex == -1) return -1;
      return aIndex.compareTo(bIndex);
    });

    return categories;
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 48.sp,
              color: Colors.grey[400],
            ),
            SizedBox(height: 12.h),
            Text(
              'Belum ada produk di database.',
              textAlign: TextAlign.center,
              style: GoogleFonts.lexend(
                fontSize: 14.sp,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48.sp, color: Colors.red[300]),
            SizedBox(height: 12.h),
            Text(
              'Gagal memuat produk',
              style: GoogleFonts.lexend(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.lexend(fontSize: 12.sp, color: Colors.grey),
            ),
            SizedBox(height: 12.h),
            TextButton(
              onPressed: () => ref.invalidate(productsProvider),
              child: Text(
                'Coba Lagi',
                style: GoogleFonts.lexend(
                  color: const Color(0xFFB71C1C),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditProductSheet(Product product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditProductSheet(product: product),
    ).then((result) {
      if (!mounted) return;
      ref.invalidate(productsProvider);
      ref.invalidate(productsByCategoryProvider);
      ref.invalidate(filteredProductsProvider);
      if (result is String) {
        AppDialogs.showStatusDialog(
          context,
          isSuccess: true,
          title: 'Berhasil',
          message: result,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F2),
      appBar: const OwnerAppBar(title: 'Produk'),
      body: Stack(
        children: [
          // Content List
          productsAsync.when(
            data: (products) {
              final categories = _buildCategories(products);
              if (categories.isEmpty) return _buildEmptyState();

              return RefreshIndicator(
                color: const Color(0xFFB71C1C),
                onRefresh: () async {
                  ref.invalidate(productsProvider);
                  ref.invalidate(productsByCategoryProvider);
                  ref.invalidate(filteredProductsProvider);
                },
                child: ListView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 100.h),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: 24.h),
                      child: ProductCategoryCard(
                        category: category,
                        onEditVariant: _showEditProductSheet,
                      ),
                    );
                  },
                ),
              );
            },
            loading:
                () => const Center(
                  child: CircularProgressIndicator(color: Color(0xFFB71C1C)),
                ),
            error: (error, _) => _buildErrorState(error),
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
