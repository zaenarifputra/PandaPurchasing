import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/product_model.dart';
import '../../../providers/product_provider.dart' hide productSearchQueryProvider;
import '../providers/product_provider.dart' show filteredCategoriesProvider, productSearchQueryProvider;
import '../widgets/product_catalog_item.dart';
import '../widgets/profile_bottom_sheet.dart';
import '../widgets/pekerja_notification_button.dart';

/// Halaman Katalog Produk (Karyawan).
/// Menampilkan semua produk per kategori dengan search bar, status badge,
/// dan realtime updates — konsisten dengan desain owner product screen.
class ProdukScreen extends ConsumerStatefulWidget {
  const ProdukScreen({super.key});

  @override
  ConsumerState<ProdukScreen> createState() => _ProdukScreenState();
}

class _ProdukScreenState extends ConsumerState<ProdukScreen> {
  RealtimeChannel? _productChannel;

  @override
  void initState() {
    super.initState();
    _listenForProductChanges();
  }

  @override
  void dispose() {
    _productChannel?.unsubscribe();
    super.dispose();
  }

  void _listenForProductChanges() {
    final channelName = 'pekerja_products_${identityHashCode(this)}';
    _productChannel = Supabase.instance.client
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
              onPressed: () {
                ref.invalidate(productsProvider);
                ref.invalidate(categoriesProvider);
              },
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

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(filteredCategoriesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F2),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leadingWidth: 0,
        leading: const SizedBox.shrink(),
        titleSpacing: 16.w,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                showPekerjaProfileBottomSheet(context, ref, null);
              },
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFB71C1C),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFB71C1C).withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.all(1.w),
                  child: const ClipOval(
                    child: Image(
                      image: AssetImage('assets/images/image-profile.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              'Produk',
              style: GoogleFonts.lexend(
                fontSize: 17.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFB71C1C),
              ),
            ),
          ],
        ),
        actions: const [PekerjaNotificationButton()],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 12.h),
            child: TextField(
              onChanged: (val) =>
                  ref.read(productSearchQueryProvider.notifier).state = val,
              decoration: InputDecoration(
                hintText: 'Cari menu...',
                hintStyle: GoogleFonts.lexend(
                  fontSize: 14.sp,
                  color: Colors.grey[400],
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: Colors.grey[600],
                  size: 20.sp,
                ),
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 12.h,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Product catalog
          Expanded(
            child: categoriesAsync.when(
              data: (categories) {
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
                    padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 24.h),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return Padding(
                        padding: EdgeInsets.only(bottom: 24.h),
                        child: _PekerjaProductCategoryCard(
                          category: category,
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFB71C1C),
                ),
              ),
              error: (error, _) => _buildErrorState(error),
            ),
          ),
        ],
      ),
    );
  }
}

/// Category card widget for pekerja product screen.
/// Matches the owner's ProductCategoryCard layout but without edit/delete buttons.
class _PekerjaProductCategoryCard extends StatelessWidget {
  final ProductCategory category;

  const _PekerjaProductCategoryCard({required this.category});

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
                '${category.products.length} Item',
                style: GoogleFonts.lexend(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFE53935),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        // List Produk
        ...category.products.map((product) {
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: ProductCatalogItem(product: product),
          );
        }),
      ],
    );
  }
}
