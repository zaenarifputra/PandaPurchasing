import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/product_model.dart';
import '../providers/product_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_list_item.dart';
import '../widgets/cart_footer_bar.dart';
import '../widgets/pilih_bahan_bottom_sheet.dart';
import 'payment_method_screen.dart';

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
    final productsByCategory = ref.watch(filteredProductsByCategoryProvider);
    final cartTotal = ref.watch(cartTotalPriceProvider);
    final cartItems = ref.watch(cartProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.all(10),
          child: Image.asset(
            'assets/images/panda_mascot.png',
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.pets,
              color: AppColors.primary,
              size: 28,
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
            onPressed: () {},
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              onChanged: (val) =>
                  ref.read(productSearchQueryProvider.notifier).state = val,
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
                  _buildCategoryHeader(
                    entry.key,
                    entry.value.length,
                  ),
                  ...entry.value.map(
                    (product) => ProductListItem(
                      product: product,
                      onAdd: () => _onAddProduct(context, ref, product),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                // space agar tidak tertutup footer
                const SizedBox(height: 80),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: cartItems.isNotEmpty
          ? CartFooterBar(
              totalPrice: cartTotal,
              onBayar: () => _onBayar(context),
            )
          : null,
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
      // Tampilkan bottom sheet pilih bahan
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => PilihBahanBottomSheet(
          availableBahan: _mixBahanOptions,
          onConfirm: (selectedBahan) {
            ref.read(cartProvider.notifier).addItem(
              product,
              selectedBahan: selectedBahan,
            );
          },
        ),
      );
    } else {
      ref.read(cartProvider.notifier).addItem(product);
    }
  }

  void _onBayar(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const PaymentMethodScreen(),
      ),
    );
  }
}
