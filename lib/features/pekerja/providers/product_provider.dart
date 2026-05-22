import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/product_model.dart';
import '../../../providers/product_provider.dart' as global;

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

      return filteredProducts.when(
        data: (products) {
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
          
          return AsyncValue.data(map);
        },
        loading: () => const AsyncValue.loading(),
        error: (error, stack) => AsyncValue.error(error, stack),
      );
    });
