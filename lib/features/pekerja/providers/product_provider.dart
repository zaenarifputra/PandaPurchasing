import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';

/// Dummy data produk sesuai Figma
final dummyProducts = <Product>[
  // ─── Kukus Kecil ───
  const Product(
    id: 'kk-1',
    name: 'Siomay Ayam',
    category: 'Kukus Kecil',
    description: 'Isi 4 pcs',
    price: 15000,
    portionSize: 4,
  ),
  const Product(
    id: 'kk-2',
    name: 'Bakpao Mini Telur Asin',
    category: 'Kukus Kecil',
    description: 'Isi 3 pcs',
    price: 18000,
    portionSize: 3,
  ),
  const Product(
    id: 'kk-3',
    name: 'Hakau Udang Kristal',
    category: 'Kukus Kecil',
    description: 'Isi 4 pcs',
    price: 22000,
    portionSize: 4,
  ),
  const Product(
    id: 'kk-4',
    name: 'Lumpia Udang',
    category: 'Kukus Kecil',
    description: 'Isi 3 pcs',
    price: 16000,
    portionSize: 3,
  ),
  const Product(
    id: 'kk-5',
    name: 'Ceker Ayam Dimsum',
    category: 'Kukus Kecil',
    description: 'Isi 4 pcs',
    price: 14000,
    portionSize: 4,
  ),
  const Product(
    id: 'kk-6',
    name: 'Tahu Udang Spesial',
    category: 'Kukus Kecil',
    description: 'Isi 3 pcs',
    price: 17000,
    portionSize: 3,
  ),
  const Product(
    id: 'kk-7',
    name: 'Pangsit Goreng',
    category: 'Kukus Kecil',
    description: 'Isi 5 pcs',
    price: 13000,
    portionSize: 5,
  ),
  const Product(
    id: 'kk-8',
    name: 'Gyoza Ayam',
    category: 'Kukus Kecil',
    description: 'Isi 4 pcs',
    price: 16000,
    portionSize: 4,
  ),

  // ─── Kukus Besar ───
  const Product(
    id: 'kb-1',
    name: 'Bakpao Ayam Jumbo',
    category: 'Kukus Besar',
    description: 'Isi 1 pcs',
    price: 12000,
    portionSize: 1,
  ),
  const Product(
    id: 'kb-2',
    name: 'Lo Mai Gai Spesial',
    category: 'Kukus Besar',
    description: 'Isi 1 pcs',
    price: 25000,
    portionSize: 1,
  ),
  const Product(
    id: 'kb-3',
    name: 'Mix',
    category: 'Kukus Besar',
    description: 'Isi 8',
    price: 45000,
    portionSize: 8,
    isMix: true,
  ),
  const Product(
    id: 'kb-4',
    name: 'Premium Mix',
    category: 'Kukus Besar',
    description: 'Isi 8',
    price: 65000,
    portionSize: 8,
    isMix: true,
  ),
  const Product(
    id: 'kb-5',
    name: 'Shumai Kepiting',
    category: 'Kukus Besar',
    description: 'Isi 2 pcs',
    price: 28000,
    portionSize: 2,
  ),

  // ─── Mentai ───
  const Product(
    id: 'mt-1',
    name: 'Ayam Mentai',
    category: 'Mentai',
    description: 'Isi 4',
    price: 22000,
    portionSize: 4,
  ),
];

/// Provider: semua produk
final allProductsProvider = Provider<List<Product>>((ref) {
  return dummyProducts;
});

/// Provider: produk dikelompokkan per kategori
final productsByCategoryProvider =
    Provider<Map<String, List<Product>>>((ref) {
  final products = ref.watch(allProductsProvider);
  final map = <String, List<Product>>{};
  for (final p in products) {
    map.putIfAbsent(p.category, () => []).add(p);
  }
  return map;
});

/// Provider: query pencarian
final productSearchQueryProvider = StateProvider<String>((ref) => '');

/// Provider: produk yang sudah difilter pencarian
final filteredProductsByCategoryProvider =
    Provider<Map<String, List<Product>>>((ref) {
  final query = ref.watch(productSearchQueryProvider).toLowerCase();
  final grouped = ref.watch(productsByCategoryProvider);

  if (query.isEmpty) return grouped;

  final result = <String, List<Product>>{};
  for (final entry in grouped.entries) {
    final filtered = entry.value
        .where((p) => p.name.toLowerCase().contains(query))
        .toList();
    if (filtered.isNotEmpty) {
      result[entry.key] = filtered;
    }
  }
  return result;
});
