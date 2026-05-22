import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/product_model.dart';
import '../../../models/cart_model.dart';
import '../../../models/transaction_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/transaction_provider.dart';
import '../../../providers/repository_providers.dart';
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
    'Smokebeef',
    'Keju',
    'Nori',
    'Lumpia',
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
    List<CartItem> cartItems,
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
    List<CartItem> items,
  ) {
    // Step 1: Bottom sheet review pesanan
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      builder:
          (_) => OrderReviewSheet(
            onLanjut: () {
              // Re-read current cart (may have changed in review sheet)
              final currentItems = ref.read(cartProvider);
              final currentTotal = ref.read(cartTotalPriceProvider);
              if (currentItems.isEmpty) return;

              // Step 2: Bottom sheet pilih metode pembayaran
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                constraints: const BoxConstraints(maxWidth: double.infinity),
                builder:
                    (_) => PaymentMethodSheet(
                      totalPrice: currentTotal,
                      onConfirm: (method) {
                        // Step 3: Process transaction ke backend
                        _processTransaction(
                          context, ref, currentItems, currentTotal, method,
                        );
                      },
                    ),
              );
            },
          ),
    );
  }

  /// Process transaction ke Supabase via RPC
  Future<void> _processTransaction(
    BuildContext context,
    WidgetRef ref,
    List<CartItem> items,
    int total,
    String paymentMethod,
  ) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: AppColors.primary),
                SizedBox(height: 16),
                Text('Memproses transaksi...'),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      // Get current user ID
      final currentUser = ref.read(currentUserProvider);
      if (currentUser == null) {
        throw Exception('User tidak terautentikasi. Silakan login ulang.');
      }

      // Convert CartItems ke TransactionItems
      final transactionItems = items.map((cartItem) {
        return TransactionItem(
          productId: cartItem.product.id,
          productName: cartItem.product.name,
          quantity: cartItem.quantity,
          pricePerItem: cartItem.product.price,
          selectedBahan: cartItem.selectedBahan,
        );
      }).toList();

      // Determine payment method enum
      final paymentMethodEnum = paymentMethod.toLowerCase() == 'qris'
          ? PaymentMethod.qris
          : PaymentMethod.tunai;

      // Create transaction object
      final transaction = Transaction(
        id: '', // Will be assigned by server
        transactionNumber: '',
        transactionDate: DateTime.now(),
        cashierId: currentUser.id,
        cashierName: currentUser.namaLengkap,
        paymentMethod: paymentMethodEnum,
        status: TransactionStatus.aktif,
        items: transactionItems,
      );

      // Call backend via repository (uses RPC)
      final transactionRepo = ref.read(transactionRepositoryProvider);
      await transactionRepo.createTransaction(transaction);

      // Dismiss loading dialog
      if (context.mounted) Navigator.of(context).pop();

      // Clear cart
      ref.read(cartProvider.notifier).clearCart();

      // Invalidate providers to refresh data
      ref.invalidate(allTransactionsProvider);
      ref.invalidate(filteredTransactionsProvider);
      ref.invalidate(todayRevenueProvider);
      ref.invalidate(todayTransactionCountProvider);
      ref.invalidate(filteredProductsByCategoryProvider);

      // Show success dialog
      if (context.mounted) {
        TransactionSuccessDialog.show(
          context,
          totalAmount: total,
          paymentMethod: paymentMethod,
        );
      }
    } catch (e) {
      // Dismiss loading dialog
      if (context.mounted) Navigator.of(context).pop();

      // Show error dialog (matching login error dialog style)
      if (context.mounted) {
        String errorMsg = e.toString().replaceAll('Exception: ', '');
        debugPrint('[KASIR] Error transaksi: $errorMsg');
        
        // Clean up error messages
        if (errorMsg.contains('Gagal membuat transaksi:')) {
          errorMsg = errorMsg.split('Gagal membuat transaksi:').last.trim();
        }
        if (errorMsg.contains('Stok') && errorMsg.contains('tidak mencukupi')) {
          // Extract just the meaningful part if it's wrapped in PostgrestException
          final match = RegExp(r'message: (.*?), code:').firstMatch(errorMsg);
          if (match != null) {
            errorMsg = match.group(1)!;
          }
        } else if (errorMsg.contains('Mix harus terdiri')) {
          errorMsg = 'Mix harus terdiri dari tepat 4 bahan berbeda';
        } else if (errorMsg.contains('tidak terautentikasi')) {
          errorMsg = 'Sesi login telah berakhir. Silakan login ulang.';
        } else if (errorMsg.contains('PostgrestException')) {
          errorMsg = 'Terjadi kesalahan server. Silakan coba lagi.';
        }

        showDialog(
          context: context,
          barrierDismissible: true,
          builder: (dialogContext) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.error_outline,
                      color: Colors.red[700],
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Title
                  Text(
                    'Transaksi Gagal',
                    style: AppTextStyles.heading2.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  // Content
                  Text(
                    errorMsg,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.grey[600],
                      fontSize: 14,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  // Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[600],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'OK',
                        style: AppTextStyles.labelSemiBold.copyWith(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    }
  }
}
