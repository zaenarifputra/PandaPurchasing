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
        data: (products) => AsyncValue.data(_groupProductsByCategory(products)),
        loading: () => const AsyncValue.loading(),
        error: (error, stack) => AsyncValue.error(error, stack),
      );
    });

Map<String, List<Product>> _groupProductsByCategory(List<Product> products) {
  final map = <String, List<Product>>{};

  final mixProducts = products.where((p) => p.isMix).toList();
  final mentaiProducts =
      products.where((p) => p.categoryId == 'mentai' && !p.isMix).toList();
  final nonMixProducts =
      products.where((p) => !p.isMix && p.categoryId != 'mentai').toList();

  if (mixProducts.isNotEmpty) {
    map['Dimsum Mix'] = mixProducts;
  }

  for (final product in nonMixProducts) {
    map.putIfAbsent(product.categoryName, () => []).add(product);
  }

  if (mentaiProducts.isNotEmpty) {
    map['Dimsum Mentai'] = [_mentaiPickerProduct(mentaiProducts)];
  }

  return map;
}

Product _mentaiPickerProduct(List<Product> mentaiProducts) {
  final activeProducts = mentaiProducts.where((p) => p.isAvailable).toList();
  final priceSource =
      activeProducts.isNotEmpty ? activeProducts.first : mentaiProducts.first;

  return Product(
    id: 'mentai_picker',
    name: 'Mentai',
    categoryId: 'mentai_picker',
    categoryName: 'Dimsum Mentai',
    description: 'Pilih 1 varian dimsum',
    price: priceSource.price,
    portionSize: 6,
    stockUnit: 'pcs',
    stockCategory: 'Dimsum',
    isAvailable: activeProducts.isNotEmpty,
  );
}
