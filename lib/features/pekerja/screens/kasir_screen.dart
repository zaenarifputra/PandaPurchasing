import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/product_model.dart';
import '../../../models/cart_model.dart';
import '../../../models/transaction_model.dart';
import '../../../data/services/app_notification_service.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/stock_provider.dart';
import '../../../providers/transaction_provider.dart';
import '../../../providers/repository_providers.dart';
import '../providers/product_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/ui_provider.dart';
import '../widgets/product_list_item.dart';
import '../widgets/cart_footer_bar.dart';
import '../widgets/pilih_bahan_bottom_sheet.dart';
import '../widgets/order_review_sheet.dart';
import '../widgets/payment_method_sheet.dart';
import '../widgets/transaction_success_dialog.dart';
import '../widgets/profile_bottom_sheet.dart';
import '../widgets/pekerja_notification_button.dart';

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

  static const _sauceOptions = [
    'Tanpa Saus',
    'Saus Sambal',
    'Saus Mentai',
    'Chili Oil',
    'Mayones',
    'Saus Tomat',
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
        leadingWidth: 0,
        leading: const SizedBox.shrink(),
        titleSpacing: 16,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                showPekerjaProfileBottomSheet(context, ref, null);
              },
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Padding(
                  padding: EdgeInsets.all(1),
                  child: ClipOval(
                    child: Image(
                      image: AssetImage('assets/images/image-profile.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Kasir',
              style: AppTextStyles.heading1.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        actions: const [PekerjaNotificationButton()],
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
                        onAdd: () {
                          _onAddProduct(context, ref, product);
                        },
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

  Future<void> _onAddProduct(
    BuildContext context,
    WidgetRef ref,
    Product product,
  ) async {
    if (product.categoryId == 'mentai_picker') {
      await _onAddMentaiProduct(context, ref);
      return;
    }

    if (!product.isAvailable) {
      await _showTransactionErrorDialog(
        context,
        title: 'Menu Tidak Aktif',
        message:
            '${product.name} sedang tidak tersedia. Hubungi owner jika menu ini perlu diaktifkan kembali.',
      );
      return;
    }

    if (product.isMix) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        constraints: const BoxConstraints(maxWidth: double.infinity),
        builder:
            (_) => PilihBahanBottomSheet(
              availableBahan: _mixBahanOptions,
              maxSelection: _mixSelectionLimit(product),
              sauceOptions: _sauceOptions,
              onConfirm: (selectedBahan, preparation, sauce) async {
                final catatan = _composeItemCatatan(
                  preparation: preparation,
                  sauce: sauce,
                );
                final prospectiveItems = _cartWithAddedItem(
                  ref.read(cartProvider),
                  product,
                  selectedBahan: selectedBahan,
                  catatan: catatan,
                );
                final stockReady = await _validateStockBeforePayment(
                  context,
                  ref,
                  prospectiveItems,
                );
                if (!stockReady || !context.mounted) return;

                ref
                    .read(cartProvider.notifier)
                    .addItem(
                      product,
                      selectedBahan: selectedBahan,
                      catatan: catatan,
                    );
              },
            ),
      );
    } else {
      final sauce = await _showSauceSelectionSheet(context, product);
      if (!context.mounted) return;
      if (sauce == null) return;

      final catatan = _composeItemCatatan(sauce: sauce);
      final prospectiveItems = _cartWithAddedItem(
        ref.read(cartProvider),
        product,
        catatan: catatan,
      );
      final stockReady = await _validateStockBeforePayment(
        context,
        ref,
        prospectiveItems,
      );
      if (!stockReady || !context.mounted) return;

      ref.read(cartProvider.notifier).addItem(product, catatan: catatan);
    }
  }

  Future<void> _onAddMentaiProduct(BuildContext context, WidgetRef ref) async {
    final allProducts = await ref.read(allProductsProvider.future);
    if (!context.mounted) return;

    final mentaiProducts =
        allProducts
            .where(
              (product) => product.categoryId == 'mentai' && !product.isMix,
            )
            .toList();

    if (mentaiProducts.isEmpty) {
      await _showTransactionErrorDialog(
        context,
        title: 'Menu Mentai Kosong',
        message: 'Belum ada varian dimsum untuk menu Mentai.',
      );
      return;
    }

    final selectedProduct = await _showMentaiVariantSheet(
      context,
      mentaiProducts,
    );
    if (selectedProduct == null || !context.mounted) return;

    if (!selectedProduct.isAvailable) {
      await _showTransactionErrorDialog(
        context,
        title: 'Menu Tidak Aktif',
        message:
            '${selectedProduct.name} Mentai sedang tidak tersedia. Hubungi owner jika menu ini perlu diaktifkan kembali.',
      );
      return;
    }

    final prospectiveItems = _cartWithAddedItem(
      ref.read(cartProvider),
      selectedProduct,
      catatan: _composeItemCatatan(preparation: 'Mentai'),
    );
    final stockReady = await _validateStockBeforePayment(
      context,
      ref,
      prospectiveItems,
    );
    if (!stockReady || !context.mounted) return;

    ref
        .read(cartProvider.notifier)
        .addItem(
          selectedProduct,
          catatan: _composeItemCatatan(preparation: 'Mentai'),
        );
  }

  Future<String?> _showSauceSelectionSheet(
    BuildContext context,
    Product product,
  ) {
    var selectedSauce = 'Tanpa Saus';

    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      builder:
          (sheetContext) => StatefulBuilder(
            builder:
                (context, setSheetState) => Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0E0E0),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Pilihan Saus',
                                style: AppTextStyles.heading2.copyWith(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pop(sheetContext),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          product.name,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children:
                              _sauceOptions.map((sauce) {
                                final isSelected = selectedSauce == sauce;
                                return GestureDetector(
                                  onTap:
                                      () => setSheetState(
                                        () => selectedSauce = sauce,
                                      ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 9,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          isSelected
                                              ? AppColors.primary.withValues(
                                                alpha: 0.08,
                                              )
                                              : const Color(0xFFFAFAFA),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color:
                                            isSelected
                                                ? AppColors.primary
                                                : const Color(0xFFE8E8E8),
                                        width: isSelected ? 1.5 : 1,
                                      ),
                                    ),
                                    child: Text(
                                      sauce,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontSize: 13,
                                        fontWeight:
                                            isSelected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                        color:
                                            isSelected
                                                ? AppColors.primary
                                                : AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed:
                                () => Navigator.pop(
                                  sheetContext,
                                  selectedSauce == 'Tanpa Saus'
                                      ? ''
                                      : selectedSauce,
                                ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Tambahkan ke Keranjang',
                              style: AppTextStyles.labelSemiBold.copyWith(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ),
    );
  }

  String? _composeItemCatatan({String? preparation, String? sauce}) {
    final parts = <String>[];
    final cleanPreparation = preparation?.trim();
    final cleanSauce = sauce?.trim();

    if (cleanPreparation != null && cleanPreparation.isNotEmpty) {
      parts.add(cleanPreparation);
    }
    if (cleanSauce != null && cleanSauce.isNotEmpty) {
      parts.add('Saus: $cleanSauce');
    }

    return parts.isEmpty ? null : parts.join(' | ');
  }

  String? _appendPlasticCatatan(String? catatan, String plasticSize) {
    final cleanPlastic = plasticSize.trim();
    if (cleanPlastic.isEmpty) return catatan;

    final plasticText = 'Plastik: $cleanPlastic';
    if (catatan == null || catatan.trim().isEmpty) return plasticText;
    if (catatan.contains('Plastik:')) return catatan;
    return '${catatan.trim()} | $plasticText';
  }

  Future<Product?> _showMentaiVariantSheet(
    BuildContext context,
    List<Product> mentaiProducts,
  ) {
    return showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      builder:
          (sheetContext) => Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0E0E0),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Pilih Dimsum Mentai',
                        style: AppTextStyles.heading2.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pilih 1 tipe dimsum. Stok varian yang dipilih akan dikurangi 6 pcs.',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...mentaiProducts.map(
                    (product) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color:
                            product.isAvailable
                                ? const Color(0xFFFAFAFA)
                                : const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: () => Navigator.pop(sheetContext, product),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        style: AppTextStyles.labelSemiBold
                                            .copyWith(
                                              fontSize: 14,
                                              color: AppColors.textPrimary,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Rp ${_formatPrice(product.price)}',
                                        style: AppTextStyles.labelSemiBold
                                            .copyWith(
                                              fontSize: 13,
                                              color: AppColors.primary,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right,
                                  color: AppColors.textSecondary,
                                ),
                              ],
                            ),
                          ),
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

  List<CartItem> _cartWithAddedItem(
    List<CartItem> currentItems,
    Product product, {
    List<String> selectedBahan = const [],
    String? catatan,
  }) {
    final normalizedSelection = [...selectedBahan]..sort();
    final updated = [...currentItems];
    final index = updated.indexWhere(
      (item) =>
          item.product.id == product.id &&
          item.catatan == catatan &&
          _sameSelection(item.selectedBahan, normalizedSelection),
    );

    if (index >= 0) {
      updated[index] = updated[index].copyWith(
        quantity: updated[index].quantity + 1,
      );
      return updated;
    }

    return [
      ...updated,
      CartItem(
        product: product,
        selectedBahan: normalizedSelection,
        catatan: catatan,
      ),
    ];
  }

  bool _sameSelection(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    final sortedA = [...a]..sort();
    for (var i = 0; i < sortedA.length; i++) {
      if (sortedA[i] != b[i]) return false;
    }
    return true;
  }

  int _mixSelectionLimit(Product product) {
    if (product.isMix) return 4;

    final descriptionMatch = RegExp(
      r'(?:isi\s*)?(\d+)\s*(?:pcs|pc|buah)?',
      caseSensitive: false,
    ).firstMatch(product.description);
    final parsedFromDescription = int.tryParse(
      descriptionMatch?.group(1) ?? '',
    );
    final requested = parsedFromDescription ?? product.portionSize;
    return requested < 1 ? 1 : requested;
  }

  int _stockDeductionPerProduct(Product product) {
    if (product.isMix) return 4;
    if (product.categoryId == 'mentai' ||
        product.categoryName.toLowerCase().contains('mentai')) {
      return 6;
    }

    return _mixSelectionLimit(product);
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  Future<bool> _validateStockBeforePayment(
    BuildContext context,
    WidgetRef ref,
    List<CartItem> items, {
    String? plasticSize,
  }) async {
    try {
      final stocks = await ref.read(allStockItemsProvider.future);
      if (!context.mounted) return false;
      final stockByKey = {
        for (final stock in stocks) _ingredientKey(stock.name): stock,
      };
      final requiredByKey = <String, int>{};
      final strictStockKeys = <String>{
        'ayam_ori',
        'ayam_udang',
        'smokebeef',
        'keju',
        'nori',
        'lumpia',
      };

      for (final item in items) {
        for (final supplyKey in _transactionSupplyKeysForProduct(
          item.product,
          catatan: item.catatan,
        )) {
          requiredByKey[supplyKey] =
              (requiredByKey[supplyKey] ?? 0) + item.quantity;
        }

        final sauceKey = _sauceKeyFromCatatan(item.catatan);
        if (sauceKey != null) {
          requiredByKey[sauceKey] =
              (requiredByKey[sauceKey] ?? 0) + item.quantity;
          strictStockKeys.add(sauceKey);
        }

        if (item.selectedBahan.isNotEmpty) {
          for (final bahan in item.selectedBahan) {
            final key = _ingredientKey(bahan);
            requiredByKey[key] = (requiredByKey[key] ?? 0) + item.quantity;
            strictStockKeys.add(key);
          }
          continue;
        }

        final ingredientKey = _productIngredientKey(item.product);
        if (ingredientKey == null) continue;
        requiredByKey[ingredientKey] =
            (requiredByKey[ingredientKey] ?? 0) +
            (_stockDeductionPerProduct(item.product) * item.quantity);
        strictStockKeys.add(ingredientKey);
      }

      final plasticKey = _plasticKey(plasticSize);
      if (plasticKey != null) {
        requiredByKey[plasticKey] = (requiredByKey[plasticKey] ?? 0) + 1;
        strictStockKeys.add(plasticKey);
      }

      for (final entry in requiredByKey.entries) {
        final stock = stockByKey[entry.key];
        final needed = entry.value;
        final label = _ingredientLabel(entry.key);

        if (stock == null) {
          if (!strictStockKeys.contains(entry.key)) {
            continue; // Skip validation for supply items not present in database
          }
          await _showStockIssueDialog(
            context,
            title: 'Stok Tidak Ditemukan',
            message:
                'Stok $label belum tersedia di database. Tambahkan stok terlebih dahulu sebelum transaksi.',
            stockKey: entry.key,
            stockLabel: label,
            available: null,
            needed: needed,
          );
          return false;
        }

        if (stock.currentQuantity <= 0) {
          await _showStockIssueDialog(
            context,
            title: 'Stok Habis',
            message:
                'Stok $label sudah habis. Restock terlebih dahulu sebelum melanjutkan transaksi.',
            stockKey: entry.key,
            stockLabel: label,
            available: stock.currentQuantity,
            needed: needed,
          );
          return false;
        }

        if (stock.currentQuantity < needed) {
          await _showStockIssueDialog(
            context,
            title: 'Stok Tidak Cukup',
            message:
                'Stok $label tidak mencukupi. Tersedia ${stock.currentQuantity} ${stock.unit.displayName}, dibutuhkan $needed ${stock.unit.displayName}.',
            stockKey: entry.key,
            stockLabel: label,
            available: stock.currentQuantity,
            needed: needed,
          );
          return false;
        }
      }

      return true;
    } catch (_) {
      if (!context.mounted) return false;
      await _showTransactionErrorDialog(
        context,
        title: 'Stok Belum Terbaca',
        message:
            'Data stok belum berhasil dimuat. Tarik ulang halaman atau coba lagi sebentar.',
      );
      return false;
    }
  }

  String? _productIngredientKey(Product product) {
    final text = '${product.name} ${product.description}'.toLowerCase();
    if (text.contains('ayam original') || text.contains('ayam ori')) {
      return 'ayam_ori';
    }
    if (text.contains('ayam udang')) return 'ayam_udang';
    if (text.contains('smokebeef') || text.contains('smoke beef')) {
      return 'smokebeef';
    }
    if (text.contains('keju')) return 'keju';
    if (text.contains('nori')) return 'nori';
    if (text.contains('lumpia')) return 'lumpia';
    return null;
  }

  List<String> _transactionSupplyKeysForProduct(
    Product product, {
    String? catatan,
  }) {
    if (product.isMix && catatan != null) {
      final prep = catatan.toLowerCase();
      if (prep.contains('bakar')) {
        return const ['tusuk_sate', 'kemasan_bakar'];
      }
      if (prep.contains('mentai')) {
        return const ['sumpit', 'kemasan_mentai'];
      }
      if (prep.contains('kukus')) {
        return const ['sumpit', 'kemasan_kukus'];
      }
    }

    final category =
        '${product.categoryId} ${product.categoryName}'.toLowerCase();
    if (category.contains('bakar')) {
      return const ['tusuk_sate', 'kemasan_bakar'];
    }
    if (category.contains('mentai')) {
      return const ['sumpit', 'kemasan_mentai'];
    }
    if (category.contains('kukus') || product.isMix) {
      return const ['sumpit', 'kemasan_kukus'];
    }
    return const [];
  }

  String? _sauceKeyFromCatatan(String? catatan) {
    if (catatan == null || catatan.trim().isEmpty) return null;
    final match = RegExp(r'Saus:\s*([^|]+)').firstMatch(catatan);
    final sauce = match?.group(1)?.trim();
    if (sauce == null || sauce.isEmpty) return null;
    return _ingredientKey(sauce);
  }

  String? _plasticKey(String? plasticSize) {
    final cleanPlastic = plasticSize?.trim();
    if (cleanPlastic == null || cleanPlastic.isEmpty) return null;
    return _ingredientKey(cleanPlastic);
  }

  String _ingredientKey(String label) {
    final normalized = label.toLowerCase().replaceAll('_', ' ').trim();
    if (normalized.contains('ayam original') ||
        normalized.contains('ayam ori')) {
      return 'ayam_ori';
    }
    if (normalized.contains('ayam udang')) return 'ayam_udang';
    if (normalized.contains('smokebeef') || normalized.contains('smoke beef')) {
      return 'smokebeef';
    }
    if (normalized.contains('keju')) return 'keju';
    if (normalized.contains('nori')) return 'nori';
    if (normalized.contains('lumpia')) return 'lumpia';
    if (normalized.contains('sumpit') || normalized.contains('chopstick')) {
      return 'sumpit';
    }
    if (normalized.contains('tusuk sate') ||
        normalized.contains('tusuk_sate') ||
        normalized.contains('tusukan') ||
        normalized.contains('skewer')) {
      return 'tusuk_sate';
    }
    if ((normalized.contains('kemasan') || normalized.contains('kotak')) &&
        normalized.contains('bakar')) {
      return 'kemasan_bakar';
    }
    if ((normalized.contains('kemasan') || normalized.contains('kotak')) &&
        normalized.contains('mentai')) {
      return 'kemasan_mentai';
    }
    if ((normalized.contains('kemasan') || normalized.contains('kotak')) &&
        normalized.contains('kukus')) {
      return 'kemasan_kukus';
    }
    if (normalized.contains('saus sambal')) return 'saus_sambal';
    if (normalized.contains('saus mentai')) return 'saus_mentai';
    if (normalized.contains('chili oil') || normalized.contains('chilli oil')) {
      return 'chili_oil';
    }
    if (normalized.contains('mayones') || normalized.contains('mayo')) {
      return 'mayones';
    }
    if (normalized.contains('saus tomat')) return 'saus_tomat';
    if (normalized.contains('plastik besar')) return 'plastik_besar';
    if (normalized.contains('plastik kecil')) return 'plastik_kecil';
    if (normalized.contains('kotak') ||
        normalized.contains('box') ||
        normalized.contains('dus') ||
        normalized.contains('mika')) {
      return 'kemasan_kukus';
    }
    if (normalized.contains('plastik') ||
        normalized.contains('kantong') ||
        normalized.contains('kresek') ||
        normalized.contains('takeaway') ||
        normalized.contains('take away')) {
      return 'plastik';
    }
    return normalized.replaceAll(' ', '_');
  }

  String _ingredientLabel(String key) {
    switch (key) {
      case 'ayam_ori':
        return 'Ayam Original';
      case 'ayam_udang':
        return 'Ayam Udang';
      case 'smokebeef':
        return 'Smokebeef';
      case 'keju':
        return 'Keju';
      case 'nori':
        return 'Nori';
      case 'lumpia':
        return 'Lumpia';
      case 'sumpit':
        return 'Sumpit';
      case 'tusuk_sate':
        return 'Tusuk Sate';
      case 'kemasan_kukus':
        return 'Kemasan Kukus';
      case 'kemasan_mentai':
        return 'Kemasan Mentai';
      case 'kemasan_bakar':
        return 'Kemasan Bakar';
      case 'plastik':
        return 'Plastik';
      case 'plastik_besar':
        return 'Plastik Besar';
      case 'plastik_kecil':
        return 'Plastik Kecil';
      case 'saus_sambal':
        return 'Saus Sambal';
      case 'saus_mentai':
        return 'Saus Mentai';
      case 'chili_oil':
        return 'Chili Oil';
      case 'mayones':
        return 'Mayones';
      case 'saus_tomat':
        return 'Saus Tomat';
      default:
        return key.replaceAll('_', ' ');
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
            onLanjut: (selectedPlastic) async {
              // Re-read current cart (may have changed in review sheet)
              final currentItems = ref.read(cartProvider);
              final currentTotal = ref.read(cartTotalPriceProvider);
              if (currentItems.isEmpty) return;

              final stockReady = await _validateStockBeforePayment(
                context,
                ref,
                currentItems,
                plasticSize: selectedPlastic,
              );
              if (!stockReady || !context.mounted) return;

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
                          context,
                          ref,
                          currentItems,
                          currentTotal,
                          method,
                          selectedPlastic,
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
    String plasticSize,
  ) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => const Center(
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
      final transactionItems = <TransactionItem>[];
      for (var index = 0; index < items.length; index++) {
        final cartItem = items[index];
        final catatan =
            index == 0
                ? _appendPlasticCatatan(cartItem.catatan, plasticSize)
                : cartItem.catatan;

        transactionItems.add(
          TransactionItem(
            productId: cartItem.product.id,
            productName: cartItem.product.name,
            quantity: cartItem.quantity,
            pricePerItem: cartItem.product.price,
            selectedBahan: cartItem.selectedBahan,
            catatan: catatan,
          ),
        );
      }

      // Determine payment method enum
      final paymentMethodEnum =
          paymentMethod.toLowerCase() == 'qris'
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
      final createdTransaction = await transactionRepo.createTransaction(
        transaction,
      );

      await AppNotificationService().createNotification(
        type: 'transaksi',
        title: 'Transaksi Baru ${createdTransaction.transactionNumber}',
        message:
            '${createdTransaction.cashierName} mencatat transaksi senilai Rp ${NumberFormat('#,###', 'id_ID').format(createdTransaction.totalAmount)}.',
        sourceTable: 'transaksi',
        sourceId: createdTransaction.id,
      );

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
      ref.invalidate(allStockItemsProvider);
      ref.invalidate(pekerjaNotificationsProvider);
      ref.read(pekerjaNotificationBadgeProvider.notifier).state = true;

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
        final errorMsg = _cleanTransactionError(e);
        debugPrint('[KASIR] Error transaksi: $errorMsg');
        await _showTransactionErrorDialog(
          context,
          title: _transactionErrorTitle(errorMsg),
          message: errorMsg,
        );
      }
    }
  }

  String _cleanTransactionError(Object error) {
    var message = error.toString().replaceAll('Exception: ', '').trim();

    if (message.contains('Gagal membuat transaksi:')) {
      message = message.split('Gagal membuat transaksi:').last.trim();
    }

    final postgrestMatch = RegExp(
      r'PostgrestException\(message:\s*(.*?)(?:,\s*code:|,\s*details:|\))',
      dotAll: true,
    ).firstMatch(message);
    if (postgrestMatch != null) {
      message = postgrestMatch.group(1)?.trim() ?? message;
    }

    final jsonMessageMatch = RegExp(
      r'"message"\s*:\s*"([^"]+)"',
    ).firstMatch(message);
    if (jsonMessageMatch != null) {
      message = jsonMessageMatch.group(1)?.trim() ?? message;
    }

    message = message.replaceAll(RegExp(r'\s+'), ' ').trim();

    if (message.contains('Stok') && message.contains('tidak mencukupi')) {
      return _humanizeStockMessage(message);
    }
    if (message.contains('Stok') && message.contains('belum tersedia')) {
      return _humanizeMissingStockMessage(message);
    }
    if (message.contains('mix_required_count') ||
        message.contains('function public.mix_required_count')) {
      return 'Konfigurasi mix di database belum diperbarui. Jalankan migration terbaru, lalu coba transaksi lagi.';
    }
    if (message.contains('Mix harus terdiri') ||
        message.contains('Jumlah bahan mix')) {
      return 'Jumlah bahan mix belum sesuai detail produk. Periksa kembali pilihan bahan mix.';
    }
    if (message.contains('tidak terautentikasi')) {
      return 'Sesi login telah berakhir. Silakan login ulang.';
    }
    if (message.contains('Produk tidak ditemukan')) {
      return 'Produk tidak ditemukan atau sudah tidak aktif.';
    }
    if (message.contains('PostgrestException')) {
      return 'Transaksi belum bisa diproses. Periksa stok bahan dan coba lagi.';
    }

    return message.isEmpty
        ? 'Transaksi belum bisa diproses. Silakan coba lagi.'
        : message;
  }

  String _humanizeStockMessage(String message) {
    final match = RegExp(
      r'Stok\s+(.+?)\s+tidak mencukupi\s+\(tersedia:\s*(\d+)\s*pcs,\s*dibutuhkan:\s*(\d+)\s*pcs\)',
      caseSensitive: false,
    ).firstMatch(message);
    if (match == null) return message;

    final key = match.group(1)?.trim() ?? '';
    final available = int.tryParse(match.group(2) ?? '') ?? 0;
    final needed = int.tryParse(match.group(3) ?? '') ?? 0;
    final label = _ingredientLabel(_ingredientKey(key));

    if (available <= 0) {
      return 'Stok $label sudah habis. Restock terlebih dahulu sebelum melanjutkan transaksi.';
    }

    return 'Stok $label tidak mencukupi. Tersedia $available pcs, dibutuhkan $needed pcs.';
  }

  String _humanizeMissingStockMessage(String message) {
    final match = RegExp(
      r'Stok\s+(.+?)\s+belum tersedia',
      caseSensitive: false,
    ).firstMatch(message);
    if (match == null) return message;

    final key = match.group(1)?.trim() ?? '';
    final label = _ingredientLabel(_ingredientKey(key));
    return 'Stok $label belum tersedia di database. Tambahkan stok terlebih dahulu sebelum transaksi.';
  }

  String _transactionErrorTitle(String message) {
    if (message.contains('habis')) return 'Stok Habis';
    if (message.contains('tidak mencukupi')) return 'Stok Tidak Cukup';
    if (message.contains('belum tersedia')) return 'Stok Tidak Ditemukan';
    if (message.contains('database')) return 'Database Belum Diperbarui';
    if (message.contains('mix')) return 'Mix Belum Sesuai';
    return 'Transaksi Gagal';
  }

  Future<void> _showStockIssueDialog(
    BuildContext context, {
    required String title,
    required String message,
    required String stockKey,
    required String stockLabel,
    required int? available,
    required int needed,
  }) {
    if (!context.mounted) return Future.value();

    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder:
          (dialogContext) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.inventory_2_outlined,
                      color: Colors.red[700],
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    title,
                    style: AppTextStyles.heading2.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.grey[600],
                      fontSize: 14,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final success = await _notifyOwnerStockIssue(
                          stockKey: stockKey,
                          stockLabel: stockLabel,
                          available: available,
                          needed: needed,
                        );
                        if (!dialogContext.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success
                                  ? 'Notifikasi stok dikirim ke owner.'
                                  : 'Notifikasi belum bisa dikirim. Coba lagi sebentar.',
                            ),
                            backgroundColor:
                                success ? Colors.green[600] : Colors.red[600],
                          ),
                        );
                      },
                      icon: const Icon(Icons.notifications_active_outlined),
                      label: Text(
                        'Beritahu Owner',
                        style: AppTextStyles.labelSemiBold.copyWith(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Colors.grey[300]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'OK',
                        style: AppTextStyles.labelSemiBold.copyWith(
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

  Future<bool> _notifyOwnerStockIssue({
    required String stockKey,
    required String stockLabel,
    required int? available,
    required int needed,
  }) {
    final availableText =
        available == null ? 'belum tersedia' : 'tersedia $available';
    return AppNotificationService().createNotification(
      type: 'stok_kritis',
      title: 'Permintaan Restock: $stockLabel',
      message:
          'Karyawan mencoba menambahkan pesanan, tetapi stok $stockLabel $availableText dan dibutuhkan $needed. Mohon segera lakukan restock.',
      sourceTable: 'stok_bahan',
      sourceId: stockKey,
    );
  }

  Future<void> _showTransactionErrorDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    if (!context.mounted) return Future.value();

    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder:
          (dialogContext) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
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
                  Text(
                    title,
                    style: AppTextStyles.heading2.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.grey[600],
                      fontSize: 14,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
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
