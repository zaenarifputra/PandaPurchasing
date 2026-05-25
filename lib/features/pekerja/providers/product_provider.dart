import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/product_model.dart';
import '../../../models/stock_model.dart';
import '../../../providers/product_provider.dart' as global;
import '../../../providers/stock_provider.dart';

// Re-export providers from global product_provider
// This maintains backward compatibility with existing code

/// Provider: semua produk
final allProductsProvider = global.productsProvider;

/// Provider: query pencarian
final productSearchQueryProvider = global.productSearchQueryProvider;

/// Provider: produk dikelompokkan per kategori
final productsByCategoryProviderPekerja = global.productsByCategoryProvider;

/// Provider: produk yang sudah difilter pencarian
final filteredProductsByCategoryProvider =
    Provider<AsyncValue<Map<String, List<Product>>>>((ref) {
      final filteredProducts = ref.watch(global.filteredProductsProvider);
      final stockItems = ref.watch(allStockItemsProvider);

      return filteredProducts.when(
        data:
            (products) => stockItems.when(
              data:
                  (stocks) => AsyncValue.data(
                    _groupProductsByCategory(
                      _applyRealtimeStockStatus(products, stocks),
                    ),
                  ),
              loading:
                  () => AsyncValue.data(_groupProductsByCategory(products)),
              error:
                  (error, stack) =>
                      AsyncValue.data(_groupProductsByCategory(products)),
            ),
        loading: () => const AsyncValue.loading(),
        error: (error, stack) => AsyncValue.error(error, stack),
      );
    });

List<Product> _applyRealtimeStockStatus(
  List<Product> products,
  List<StockItem> stocks,
) {
  final stockByKey = {for (final stock in stocks) _stockKey(stock.name): stock};

  return products.map((product) {
    final isInStock =
        product.isMix
            ? _hasEnoughMixStock(product, stockByKey)
            : _hasEnoughProductStock(product, stockByKey);

    return product.copyWith(isAvailable: product.isAvailable && isInStock);
  }).toList();
}

Map<String, List<Product>> _groupProductsByCategory(List<Product> products) {
  final map = <String, List<Product>>{};

  // Separate mix products and non-mix products
  final mixProducts = products.where((p) => p.isMix).toList();
  final nonMixProducts = products.where((p) => !p.isMix).toList();

  // Place Dimsum Mix at the very top
  if (mixProducts.isNotEmpty) {
    map['Dimsum Mix'] = mixProducts;
  }

  // Group the rest by categoryName
  for (final product in nonMixProducts) {
    map.putIfAbsent(product.categoryName, () => []).add(product);
  }

  return map;
}

bool _hasEnoughProductStock(
  Product product,
  Map<String, StockItem> stockByKey,
) {
  final stock = stockByKey[_productStockKey(product)];
  if (stock == null) return false;

  final requiredQuantity = product.portionSize < 1 ? 1 : product.portionSize;
  return stock.currentQuantity >= requiredQuantity &&
      _hasEnoughSupplyStock(product, stockByKey);
}

bool _hasEnoughMixStock(Product product, Map<String, StockItem> stockByKey) {
  final requiredQuantity = product.portionSize < 1 ? 1 : product.portionSize;
  final availableKeys =
      product.availableBahan.isNotEmpty
          ? product.availableBahan
          : const [
            'ayam_ori',
            'ayam_udang',
            'smokebeef',
            'keju',
            'nori',
            'lumpia',
          ];

  final totalAvailable = availableKeys.fold<int>(0, (total, bahan) {
    return total + (stockByKey[_stockKey(bahan)]?.currentQuantity ?? 0);
  });

  return totalAvailable >= requiredQuantity &&
      _hasEnoughSupplyStock(product, stockByKey);
}

bool _hasEnoughSupplyStock(Product product, Map<String, StockItem> stockByKey) {
  for (final supplyKey in _transactionSupplyKeysForProduct(product)) {
    final stock = stockByKey[supplyKey];
    if (stock == null || stock.currentQuantity < 1) return false;
  }

  return true;
}

List<String> _transactionSupplyKeysForProduct(Product product) {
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

String _productStockKey(Product product) {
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
  return _stockKey(product.name);
}

String _stockKey(String value) {
  final normalized = value.toLowerCase().replaceAll('_', ' ').trim();
  if (normalized.contains('ayam original') || normalized.contains('ayam ori')) {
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
  if (normalized.contains('kotak') ||
      normalized.contains('box') ||
      normalized.contains('dus') ||
      normalized.contains('mika')) {
    return 'kemasan_kukus';
  }

  return normalized
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'_+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');
}
