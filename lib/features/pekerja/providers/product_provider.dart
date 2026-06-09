import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/product_model.dart';
import '../../../providers/product_provider.dart' as global;

// Re-export providers from global product_provider
// This maintains backward compatibility with existing code

/// Provider: semua produk
final allProductsProvider = global.productsProvider;

/// Provider: query pencarian
final productSearchQueryProvider = global.productSearchQueryProvider;

/// Provider: produk dikelompokkan per kategori (used by kasir_screen)
final productsByCategoryProviderPekerja = global.productsByCategoryProvider;

/// Provider: produk yang sudah difilter pencarian, dikelompokkan per kategori
/// (backward-compatible `Map<String, List<Product>>` — used by kasir_screen)
final filteredProductsByCategoryProvider =
    Provider<AsyncValue<Map<String, List<Product>>>>((ref) {
  final filteredProducts = ref.watch(global.filteredProductsProvider);

  return filteredProducts.when(
    data: (products) =>
        AsyncValue.data(_groupProductsByCategoryForKasir(products)),
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

/// Provider: produk yang sudah difilter, dikelompokkan menggunakan
/// categoriesProvider (konsisten dengan owner product screen).
/// Digunakan oleh produk_screen karyawan.
final filteredCategoriesProvider =
    Provider<AsyncValue<List<ProductCategory>>>((ref) {
  final filteredProducts = ref.watch(global.filteredProductsProvider);
  final categoriesAsync = ref.watch(global.categoriesProvider);

  return filteredProducts.when(
    data: (products) => categoriesAsync.when(
      data: (menuCategories) =>
          AsyncValue.data(_buildCategories(products, menuCategories)),
      loading: () => const AsyncValue.loading(),
      error: (error, stack) => AsyncValue.error(error, stack),
    ),
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

/// Grouping lama (untuk kasir_screen backward compat)
Map<String, List<Product>> _groupProductsByCategoryForKasir(
    List<Product> products) {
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

/// Build categories with logic matching owner product screen.
/// Groups products based on the product_categories table.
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
    if (category.id.toLowerCase() == 'saos') continue;
    final productsInCategory = [...(grouped[category.id] ?? <Product>[])]
      ..sort((a, b) => a.name.compareTo(b.name));
    
    // Workers only need categories that have active products.
    if (productsInCategory.isEmpty) continue;

    categories.add(
      ProductCategory(
        id: category.id,
        name: _displayCategoryName(category),
        products: productsInCategory,
      ),
    );
    knownIds.add(category.id);
  }

  // Fallback: products whose categoryId is not in product_categories table
  for (final entry in grouped.entries) {
    if (entry.key.toLowerCase() == 'saos') continue;
    if (knownIds.contains(entry.key)) continue;
    final productsInCategory = [...entry.value]
      ..sort((a, b) => a.name.compareTo(b.name));
    
    if (productsInCategory.isEmpty) continue;

    final categoryName = productsInCategory.isNotEmpty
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
