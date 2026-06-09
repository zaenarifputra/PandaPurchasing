import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/utils/dialog_utils.dart';
import '../../../../data/services/app_notification_service.dart';
import '../../../../models/product_model.dart';
import '../../../../providers/product_provider.dart';
import '../../../../providers/repository_providers.dart';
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
                ref.invalidate(categoriesProvider);
                ref.invalidate(productsByCategoryProvider);
                ref.invalidate(filteredProductsProvider);
                ref.invalidate(allStockItemsProvider);
                ref.invalidate(criticalStockItemsProvider);
                ref.invalidate(lowStockItemsProvider);
              },
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'product_categories',
              callback: (_) {
                if (!mounted) return;
                ref.invalidate(categoriesProvider);
                ref.invalidate(productsByCategoryProvider);
                ref.invalidate(filteredProductsProvider);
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
    final currentProducts = ref.read(productsProvider).valueOrNull;
    if (currentProducts != null && currentProducts.length >= 30) {
      AppDialogs.showStatusDialog(
        context,
        isSuccess: false,
        title: 'Batas Menu Tercapai',
        message: 'Menu produk maksimal 30 menu aktif.',
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddProductSheet(),
    ).then((result) {
      if (!mounted) return;
      ref.invalidate(productsProvider);
      ref.invalidate(categoriesProvider);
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

  List<ProductCategory> _buildCategories(
    List<Product> products,
    List<ProductCategory> menuCategories,
  ) {
    final grouped = <String, List<Product>>{};

    for (final product in products) {
      grouped.putIfAbsent(product.categoryId, () => []).add(product);
    }

    final categories = <ProductCategory>[];
    final knownIds = <String>{};

    for (final category in menuCategories) {
      if (category.id.toLowerCase() == 'saos') continue; // Hide saos category
      final productsInCategory = [...(grouped[category.id] ?? <Product>[])]
        ..sort((a, b) => a.name.compareTo(b.name));
      categories.add(
        ProductCategory(
          id: category.id,
          name: _displayCategoryName(category),
          products: productsInCategory,
        ),
      );
      knownIds.add(category.id);
    }

    for (final entry in grouped.entries) {
      if (entry.key.toLowerCase() == 'saos') continue; // Hide saos category
      if (knownIds.contains(entry.key)) continue;
      final productsInCategory = [...entry.value]
        ..sort((a, b) => a.name.compareTo(b.name));
      final categoryName =
          productsInCategory.isNotEmpty
              ? productsInCategory.first.categoryName
              : entry.key;
      categories.add(
        ProductCategory(
          id: entry.key,
          name: categoryName.replaceFirst('Dimsum ', ''),
          products: productsInCategory,
        ),
      );
    }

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

  String _displayCategoryName(ProductCategory category) {
    switch (category.id) {
      case 'mix':
        return 'Mix';
      case 'kukus_kecil':
        return 'Kukus Kecil';
      case 'kukus_besar':
        return 'Kukus Besar';
      case 'mentai':
        return 'Mentai Series';
      default:
        return category.name.replaceFirst('Dimsum ', '');
    }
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
      ref.invalidate(categoriesProvider);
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

  Future<void> _showCategorySheet({ProductCategory? category}) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _CategoryFormSheet(category: category),
    );
    if (result == null || !mounted) return;

    try {
      final repository = ref.read(productRepositoryProvider);
      ProductCategory savedCategory;
      if (category == null) {
        savedCategory = await repository.createCategory(result);
      } else {
        savedCategory = await repository.updateCategory(category, result);
      }

      await AppNotificationService().createNotification(
        type: 'produk',
        title:
            category == null ? 'Kategori Ditambahkan' : 'Kategori Diperbarui',
        message:
            category == null
                ? 'Kategori ${savedCategory.name} berhasil ditambahkan.'
                : 'Kategori ${category.name} diperbarui menjadi ${savedCategory.name}.',
        sourceTable: 'product_categories',
        sourceId: savedCategory.id,
      );

      ref.invalidate(categoriesProvider);
      ref.invalidate(productsProvider);
      ref.invalidate(productsByCategoryProvider);
      ref.invalidate(filteredProductsProvider);

      if (mounted) {
        AppDialogs.showStatusDialog(
          context,
          isSuccess: true,
          title: 'Berhasil',
          message:
              category == null
                  ? 'Kategori berhasil ditambahkan.'
                  : 'Kategori berhasil diperbarui.',
        );
      }
    } catch (e) {
      if (mounted) {
        AppDialogs.showStatusDialog(
          context,
          isSuccess: false,
          title: category == null ? 'Gagal Menambah' : 'Gagal Mengedit',
          message: e.toString(),
        );
      }
    }
  }

  Future<void> _confirmDeleteCategory(ProductCategory category) async {
    if (category.products.isNotEmpty) {
      AppDialogs.showStatusDialog(
        context,
        isSuccess: false,
        title: 'Kategori Masih Terpakai',
        message: 'Pindahkan atau hapus produk di kategori ini terlebih dahulu.',
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(
              'Hapus Kategori?',
              style: GoogleFonts.lexend(fontWeight: FontWeight.w700),
            ),
            content: Text(
              'Kategori "${category.name}" akan dihapus dari daftar menu.',
              style: GoogleFonts.lexend(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Hapus'),
              ),
            ],
          ),
    );

    if (confirmed != true) return;

    try {
      await ref.read(productRepositoryProvider).deleteCategory(category.id);
      await AppNotificationService().createNotification(
        type: 'produk',
        title: 'Kategori Dihapus',
        message: 'Kategori ${category.name} berhasil dihapus.',
        sourceTable: 'product_categories',
        sourceId: category.id,
      );
      ref.invalidate(categoriesProvider);
      ref.invalidate(productsByCategoryProvider);
      if (mounted) {
        AppDialogs.showStatusDialog(
          context,
          isSuccess: true,
          title: 'Berhasil',
          message: 'Kategori berhasil dihapus.',
        );
      }
    } catch (e) {
      if (mounted) {
        AppDialogs.showStatusDialog(
          context,
          isSuccess: false,
          title: 'Gagal Menghapus',
          message: e.toString(),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F2),
      appBar: const OwnerAppBar(title: 'Produk'),
      body: Stack(
        children: [
          // Content List
          productsAsync.when(
            data: (products) {
              return categoriesAsync.when(
                data: (menuCategories) {
                  final categories = _buildCategories(products, menuCategories);
                  if (categories.isEmpty) return _buildEmptyState();

                  return RefreshIndicator(
                    color: const Color(0xFFB71C1C),
                    onRefresh: () async {
                      ref.invalidate(productsProvider);
                      ref.invalidate(categoriesProvider);
                      ref.invalidate(productsByCategoryProvider);
                      ref.invalidate(filteredProductsProvider);
                    },
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 100.h),
                      itemCount: categories.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Padding(
                            padding: EdgeInsets.only(bottom: 20.h),
                            child: _buildProductToolbar(
                              products.length,
                              categories.length,
                            ),
                          );
                        }
                        final category = categories[index - 1];
                        return Padding(
                          padding: EdgeInsets.only(bottom: 24.h),
                          child: ProductCategoryCard(
                            category: category,
                            onEditVariant: _showEditProductSheet,
                            onEditCategory:
                                () => _showCategorySheet(category: category),
                            onDeleteCategory:
                                () => _confirmDeleteCategory(category),
                          ),
                        );
                      },
                    ),
                  );
                },
                loading:
                    () => const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFB71C1C),
                      ),
                    ),
                error: (error, _) => _buildErrorState(error),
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

  Widget _buildProductToolbar(int productCount, int categoryCount) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFFFCDD2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$categoryCount/10 Kategori',
                  style: GoogleFonts.lexend(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1E1E1E),
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  '$productCount/30 menu aktif',
                  style: GoogleFonts.lexend(
                    fontSize: 11.sp,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: categoryCount >= 10 ? null : () => _showCategorySheet(),
            icon: Icon(Icons.add_rounded, size: 16.sp),
            label: Text(
              'Kategori',
              style: GoogleFonts.lexend(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFB71C1C),
              side: const BorderSide(color: Color(0xFFB71C1C)),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryFormSheet extends StatefulWidget {
  const _CategoryFormSheet({this.category});

  final ProductCategory? category;

  @override
  State<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<_CategoryFormSheet> {
  final TextEditingController _nameController = TextEditingController();

  bool get _isEdit => widget.category != null;
  bool get _canSave => _nameController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.category?.name ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_canSave) return;
    Navigator.pop(context, _nameController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      padding: EdgeInsets.only(
        left: 24.w,
        right: 24.w,
        top: 24.h,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          SizedBox(height: 24.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  _isEdit ? 'Edit Kategori' : 'Tambah Kategori',
                  style: GoogleFonts.lexend(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1E1E1E),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          SizedBox(height: 22.h),
          Text(
            'Nama Kategori',
            style: GoogleFonts.lexend(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E1E1E),
            ),
          ),
          SizedBox(height: 8.h),
          TextField(
            controller: _nameController,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              hintText: 'Contoh: Kukus Jumbo',
              hintStyle: GoogleFonts.lexend(
                fontSize: 14.sp,
                color: Colors.grey[400],
              ),
              filled: true,
              fillColor: const Color(0xFFF5F5F5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 14.h,
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'Maksimal 10 kategori menu. Produk di kategori yang diedit akan ikut berpindah.',
            style: GoogleFonts.lexend(
              fontSize: 11.sp,
              color: Colors.grey[600],
              height: 1.4,
            ),
          ),
          SizedBox(height: 24.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _canSave ? _save : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB71C1C),
                disabledBackgroundColor: Colors.grey[300],
                padding: EdgeInsets.symmetric(vertical: 16.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
              ),
              child: Text(
                _isEdit ? 'Simpan Kategori' : 'Tambah Kategori',
                style: GoogleFonts.lexend(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
