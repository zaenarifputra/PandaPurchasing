import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/product_model.dart';
import '../../../models/cart_model.dart';
import '../providers/product_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_list_item.dart';
import '../widgets/cart_footer_bar.dart';
import '../widgets/pilih_bahan_bottom_sheet.dart';
import '../widgets/order_review_sheet.dart';
import '../widgets/payment_method_sheet.dart';
import '../widgets/transaction_success_dialog.dart';
import '../widgets/profile_bottom_sheet.dart';
import '../providers/ui_provider.dart';

/// Halaman Kasir (Point of Sale).
/// Menampilkan daftar produk berdasarkan kategori,
/// search bar, dan cart footer di bawah.
class KasirScreen extends ConsumerWidget {
  const KasirScreen({super.key});

  static const _mixBahanOptions = [
    'Ayam Original',
    'Ayam Udang',
    'Ayam Jamur',
    'Sapi Lada Hitam',
    'Telur Puyuh',
    'Kepiting Merah',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsByCategoryAsync = ref.watch(
      filteredProductsByCategoryProvider,
    );
    final cartTotal = ref.watch(cartTotalPriceProvider);
    final cartItems = ref.watch(cartProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: GestureDetector(
          onTap: () {
            showPekerjaProfileBottomSheet(context, ref, null);
          },
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Image.asset(
              'assets/images/panda_mascot.png',
              fit: BoxFit.contain,
              errorBuilder:
                  (_, __, ___) => const Icon(
                    Icons.pets,
                    color: AppColors.primary,
                    size: 28,
                  ),
            ),
          ),
        ),
        title: Text(
          'Kasir',
          style: AppTextStyles.heading1.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, size: 26),
            color: AppColors.textPrimary,
            onPressed: () {
              ref.read(showNotifikasiProvider.notifier).state = true;
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: productsByCategoryAsync.when(
        data:
            (productsByCategory) => _buildContent(
              context,
              ref,
              productsByCategory,
              cartTotal,
              cartItems,
            ),
        loading:
            () => const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
        error:
            (error, stack) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.error,
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Gagal memuat produk',
                    style: AppTextStyles.heading2.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    error.toString(),
                    style: AppTextStyles.bodyRegular.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      ref.invalidate(filteredProductsByCategoryProvider);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    Map<String, List<Product>> productsByCategory,
    int cartTotal,
    List<CartItem> cartItems, // Changed from List<dynamic>
  ) {
    return Stack(
      children: [
        Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: TextField(
                onChanged:
                    (val) =>
                        ref.read(productSearchQueryProvider.notifier).state =
                            val,
                decoration: InputDecoration(
                  hintText: 'Cari menu kukusan...',
                  hintStyle: AppTextStyles.inputPlaceholder.copyWith(
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.textSecondary,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF5F5F5),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            // Product list
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final entry in productsByCategory.entries) ...[
                    _buildCategoryHeader(entry.key, entry.value.length),
                    ...entry.value.map(
                      (product) => ProductListItem(
                        product: product,
                        onAdd: () => _onAddProduct(context, ref, product),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  // space agar tidak tertutup footer
                  if (cartItems.isNotEmpty) const SizedBox(height: 100),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),

        // Floating cart footer
        if (cartItems.isNotEmpty)
          Positioned(
            left: 16,
            right: 16,
            bottom: 12,
            child: CartFooterBar(
              totalPrice: cartTotal,
              onBayar: () => _onBayar(context, ref, cartTotal, cartItems),
            ),
          ),
      ],
    );
  }

  Widget _buildCategoryHeader(String category, int itemCount) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            category,
            style: AppTextStyles.heading1.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            '$itemCount ITEM',
            style: AppTextStyles.labelSemiBold.copyWith(
              fontSize: 12,
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _onAddProduct(BuildContext context, WidgetRef ref, Product product) {
    if (product.isMix) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        constraints: const BoxConstraints(maxWidth: double.infinity),
        builder:
            (_) => PilihBahanBottomSheet(
              availableBahan: _mixBahanOptions,
              onConfirm: (selectedBahan) {
                ref
                    .read(cartProvider.notifier)
                    .addItem(product, selectedBahan: selectedBahan);
              },
            ),
      );
    } else {
      ref.read(cartProvider.notifier).addItem(product);
    }
  }

  void _onBayar(
    BuildContext context,
    WidgetRef ref,
    int total,
    List<CartItem> items, // Changed from List<dynamic>
  ) {
    // Step 1: Bottom sheet review pesanan
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      builder:
          (_) => OrderReviewSheet(
            cartItems: items,
            totalPrice: total,
            onLanjut: () {
              // Step 2: Bottom sheet pilih metode pembayaran
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                constraints: const BoxConstraints(maxWidth: double.infinity),
                builder:
                    (_) => PaymentMethodSheet(
                      totalPrice: total,
                      onConfirm: (method) {
                        // Step 3: Clear cart
                        ref.read(cartProvider.notifier).clearCart();

                        // Step 4: Popup transaksi berhasil
                        TransactionSuccessDialog.show(
                          context,
                          totalAmount: total,
                          paymentMethod: method,
                        );
                      },
                    ),
              );
            },
          ),
    );
  }
}
