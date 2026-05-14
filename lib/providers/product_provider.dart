import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';
import 'repository_providers.dart';

/// Products Provider
final productsProvider = FutureProvider<List<Product>>((ref) async {
  final repository = ref.watch(productRepositoryProvider);
  return await repository.getProducts();
});

/// Categories Provider
final categoriesProvider = FutureProvider<List<ProductCategory>>((ref) async {
  final repository = ref.watch(productRepositoryProvider);
  return await repository.getCategories();
});

/// Search Query Provider
final productSearchQueryProvider = StateProvider<String>((ref) => '');

/// Filtered Products Provider
final filteredProductsProvider = FutureProvider<List<Product>>((ref) async {
  final query = ref.watch(productSearchQueryProvider);
  final repository = ref.watch(productRepositoryProvider);

  if (query.isEmpty) {
    return await repository.getProducts();
  }

  return await repository.searchProducts(query);
});

/// Products By Category Provider
final productsByCategoryProvider = FutureProvider<Map<String, List<Product>>>((
  ref,
) async {
  final products = await ref.watch(productsProvider.future);
  final map = <String, List<Product>>{};

  for (final product in products) {
    map.putIfAbsent(product.categoryName, () => []).add(product);
  }

  return map;
});
