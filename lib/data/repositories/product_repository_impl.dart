import 'product_repository.dart';
import '../../models/product_model.dart';
import '../services/product_service.dart';
import '../services/stock_service.dart';

/// Product Repository Implementation
///
/// Implementasi dari ProductRepository interface dengan Supabase.
class ProductRepositoryImpl implements ProductRepository {
  final ProductService _productService;
  final StockService _stockService;
  static const int maxCategories = 10;
  static const int maxProducts = 30;

  ProductRepositoryImpl({
    required ProductService productService,
    required StockService stockService,
  }) : _productService = productService,
       _stockService = stockService;

  @override
  Future<List<Product>> getProducts() async {
    try {
      final categoryNames = await _safeCategoryNameMap();
      final response = await _productService.getAllProducts();
      final products =
          response.map((json) => _mapToProduct(json, categoryNames)).toList();
      return products;
    } catch (e) {
      throw Exception('Gagal mengambil data produk: ${e.toString()}');
    }
  }

  @override
  Future<Product> getProductById(String productId) async {
    try {
      final id = int.parse(productId);
      final response = await _productService.getProductById(id);
      if (response == null) {
        throw Exception('Produk tidak ditemukan');
      }
      final categoryNames = await _safeCategoryNameMap();
      return _mapToProduct(response, categoryNames);
    } catch (e) {
      throw Exception('Gagal mengambil produk: ${e.toString()}');
    }
  }

  @override
  Future<List<Product>> getProductsByCategory(String categoryId) async {
    try {
      final products = await getProducts();
      return products
          .where((product) => product.categoryId == categoryId)
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil produk: ${e.toString()}');
    }
  }

  @override
  Future<List<ProductCategory>> getCategories() async {
    try {
      final products = await getProducts();
      final categories = <String, ProductCategory>{};

      for (final category in await _safeProductCategories()) {
        final id = category['id']?.toString() ?? '';
        final name = category['name']?.toString() ?? '';
        if (id.isEmpty || name.isEmpty) continue;
        categories[id] = ProductCategory(id: id, name: name);
      }

      for (final product in products) {
        categories[product.categoryId] = ProductCategory(
          id: product.categoryId,
          name: product.categoryName,
        );
      }

      return categories.values.toList()..sort(
        (a, b) => _categorySortKey(a.id).compareTo(_categorySortKey(b.id)),
      );
    } catch (e) {
      throw Exception('Gagal mengambil kategori: ${e.toString()}');
    }
  }

  @override
  Future<ProductCategory> createCategory(String name) async {
    try {
      final normalizedName = name.trim();
      if (normalizedName.isEmpty) {
        throw Exception('Nama kategori tidak boleh kosong');
      }

      final categories = await getCategories();
      if (categories.length >= maxCategories) {
        throw Exception('Kategori menu maksimal $maxCategories kategori.');
      }

      final categoryId = _slugify(normalizedName);
      if (categoryId.isEmpty) {
        throw Exception('Nama kategori tidak valid');
      }
      if (categories.any((category) => category.id == categoryId)) {
        throw Exception('Kategori "$normalizedName" sudah ada.');
      }

      final response = await _productService.createProductCategory({
        'id': categoryId,
        'name': normalizedName,
        'sort_order': categories.length,
      });
      return _mapToProductCategory(response);
    } catch (e) {
      throw Exception('Gagal membuat kategori: ${e.toString()}');
    }
  }

  @override
  Future<ProductCategory> updateCategory(
    ProductCategory category,
    String name,
  ) async {
    try {
      final normalizedName = name.trim();
      if (normalizedName.isEmpty) {
        throw Exception('Nama kategori tidak boleh kosong');
      }

      final categories = await getCategories();
      if (categories.any(
        (item) =>
            item.id != category.id &&
            item.name.toLowerCase() == normalizedName.toLowerCase(),
      )) {
        throw Exception('Kategori "$normalizedName" sudah ada.');
      }

      final response = await _productService.updateProductCategory(
        category.id,
        {'name': normalizedName},
      );
      return _mapToProductCategory(response);
    } catch (e) {
      throw Exception('Gagal mengedit kategori: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    try {
      final products = await getProductsByCategory(categoryId);
      if (products.isNotEmpty) {
        throw Exception('Kategori masih memiliki produk.');
      }
      await _productService.deleteProductCategory(categoryId);
    } catch (e) {
      throw Exception('Gagal menghapus kategori: ${e.toString()}');
    }
  }

  @override
  Future<List<Product>> searchProducts(String query) async {
    try {
      final allProducts = await getProducts();
      return allProducts
          .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    } catch (e) {
      throw Exception('Gagal mencari produk: ${e.toString()}');
    }
  }

  @override
  Future<void> updateProductAvailability(String id, bool isAvailable) async {
    try {
      final productId = int.parse(id);
      await _productService.updateProduct(productId, {
        'is_active': isAvailable,
      });
    } catch (e) {
      throw Exception('Gagal update ketersediaan produk: ${e.toString()}');
    }
  }

  @override
  Future<Product> createProduct(Product product) async {
    try {
      final activeProducts = await _productService.countActiveProducts();
      if (activeProducts >= maxProducts) {
        throw Exception('Menu produk maksimal $maxProducts menu.');
      }

      await _ensureCategoryExists(product.categoryId, product.categoryName);
      final data = {
        'tipe': _mapTipeToDb(product.categoryId),
        'varian': _mapVarianToDb(product.name),
        'harga': product.price,
        'deskripsi': product.description,
        'is_active': product.isAvailable,
      };

      final response = await _productService.createProduct(data);
      await _ensureProductStock(
        data['varian'].toString(),
        unit: product.stockUnit,
        category: product.stockCategory,
      );
      final categoryNames = await _safeCategoryNameMap();
      return _mapToProduct(response, categoryNames);
    } catch (e) {
      throw Exception('Gagal membuat produk: ${e.toString()}');
    }
  }

  @override
  Future<Product> updateProduct(Product product) async {
    try {
      final id = int.parse(product.id);
      await _ensureCategoryExists(product.categoryId, product.categoryName);
      final currentProduct = await _productService.getProductById(id);
      final oldVarian = currentProduct?['varian']?.toString();
      final data = {
        'tipe': _mapTipeToDb(product.categoryId),
        'varian': _mapVarianToDb(product.name),
        'harga': product.price,
        'deskripsi': product.description,
        'is_active': product.isAvailable,
      };

      final response = await _productService.updateProduct(id, data);
      final newVarian = data['varian'].toString();
      await _ensureProductStock(
        newVarian,
        unit: product.stockUnit,
        category: product.stockCategory,
      );
      if (oldVarian != null && oldVarian != newVarian) {
        await _cleanupUnusedProductStock(oldVarian);
      }
      final categoryNames = await _safeCategoryNameMap();
      return _mapToProduct(response, categoryNames);
    } catch (e) {
      throw Exception('Gagal update produk: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteProduct(String productId) async {
    try {
      final id = int.parse(productId);
      final currentProduct = await _productService.getProductById(id);
      final oldVarian = currentProduct?['varian']?.toString();
      await _productService.deleteProduct(id);
      if (oldVarian != null) {
        await _cleanupUnusedProductStock(oldVarian);
      }
    } catch (e) {
      throw Exception('Gagal menghapus produk: ${e.toString()}');
    }
  }

  Future<void> _ensureProductStock(
    String varian, {
    String? unit,
    String? category,
  }) async {
    if (varian == 'mix') return;
    await _stockService.ensureStockExists(
      varian,
      unit: unit,
      category: category,
    );
  }

  Future<void> _cleanupUnusedProductStock(String varian) async {
    if (varian == 'mix') return;

    final activeCount = await _productService.countActiveProductsByVariant(
      varian,
    );
    if (activeCount > 0) return;

    try {
      await _stockService.deleteStockByBahan(varian);
    } catch (_) {
      // Product changes should not be blocked if an older database has not
      // enabled stock deletion yet. The migration adds the missing policy.
    }
  }

  // Helper method to map database response to Product model
  Product _mapToProduct(
    Map<String, dynamic> json, [
    Map<String, String> categoryNames = const {},
  ]) {
    final tipe = json['tipe'] as String;
    final varian = json['varian'] as String;
    final description = json['deskripsi']?.toString();
    final categoryId = varian == 'mix' ? 'mix' : tipe;
    final categoryName =
        varian == 'mix'
            ? categoryNames['mix'] ?? 'Dimsum Mix'
            : categoryNames[tipe] ?? _formatTipeName(tipe);

    return Product(
      id: json['id'].toString(),
      name: _formatProductName(tipe, varian),
      categoryId: categoryId,
      categoryName: categoryName,
      description:
          description != null && description.trim().isNotEmpty
              ? description
              : _getDescription(tipe),
      price: json['harga'] as int,
      isAvailable: json['is_active'] as bool? ?? true,
      isMix: varian == 'mix',
      availableBahan:
          varian == 'mix'
              ? [
                'ayam_ori',
                'ayam_udang',
                'smokebeef',
                'keju',
                'nori',
                'lumpia',
              ]
              : [],
      portionSize: _getPortionSize(tipe, description, isMix: varian == 'mix'),
      stockUnit: json['stock_unit']?.toString() ?? 'pcs',
      stockCategory: json['stock_category']?.toString() ?? 'Dimsum',
    );
  }

  String _formatProductName(String tipe, String varian) {
    if (varian == 'mix') {
      return 'Mix';
    }
    return _formatVarianName(varian);
  }

  String _formatTipeName(String tipe) {
    switch (tipe) {
      case 'kukus_kecil':
        return 'Dimsum Kukus Kecil';
      case 'kukus_besar':
        return 'Dimsum Kukus Besar';
      case 'mentai':
        return 'Dimsum Mentai';
      case 'mix':
        return 'Dimsum Mix';
      default:
        return _titleCaseWords(tipe.replaceAll('_', ' '));
    }
  }

  String _formatVarianName(String varian) {
    switch (varian) {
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
      case 'mix':
        return 'Mix';
      default:
        return varian
            .replaceAll('_', ' ')
            .split(' ')
            .where((word) => word.isNotEmpty)
            .map((word) => word[0].toUpperCase() + word.substring(1))
            .join(' ');
    }
  }

  String _getDescription(String tipe) {
    switch (tipe) {
      case 'kukus_kecil':
        return 'Isi 4 pcs';
      case 'kukus_besar':
        return 'Isi 8 pcs';
      case 'mentai':
        return 'Isi 4 pcs dengan saus mentai';
      default:
        return '';
    }
  }

  int _getPortionSize(String tipe, String? description, {bool isMix = false}) {
    if (isMix) return 4;
    if (tipe == 'mentai') return 6;

    final parsed = int.tryParse(
      RegExp(r'(\d+)').firstMatch(description ?? '')?.group(1) ?? '',
    );
    if (parsed != null && parsed > 0) return parsed;

    switch (tipe) {
      case 'kukus_kecil':
        return 4;
      case 'kukus_besar':
        return 8;
      case 'mentai':
        return 6;
      default:
        return 1;
    }
  }

  String _mapTipeToDb(String categoryId) {
    return _slugify(categoryId);
  }

  String _mapVarianToDb(String productName) {
    final lowerName = productName.toLowerCase();
    // Extract varian from product name
    if (lowerName.contains('ayam original')) return 'ayam_ori';
    if (lowerName.contains('ayam udang')) return 'ayam_udang';
    if (lowerName.contains('smokebeef') || lowerName.contains('smoke beef')) {
      return 'smokebeef';
    }
    if (lowerName.contains('keju')) return 'keju';
    if (lowerName.contains('nori')) return 'nori';
    if (lowerName.contains('lumpia')) return 'lumpia';
    if (lowerName.contains('mix')) return 'mix';
    return _slugify(productName);
  }

  int _categorySortKey(String id) {
    switch (id) {
      case 'mix':
        return 0;
      case 'kukus_kecil':
        return 1;
      case 'kukus_besar':
        return 2;
      case 'mentai':
        return 3;
      default:
        return 100;
    }
  }

  ProductCategory _mapToProductCategory(Map<String, dynamic> json) {
    return ProductCategory(
      id: json['id'].toString(),
      name: json['name'].toString(),
    );
  }

  Future<List<Map<String, dynamic>>> _safeProductCategories() async {
    try {
      return await _productService.getProductCategories();
    } catch (_) {
      return const [];
    }
  }

  Future<Map<String, String>> _safeCategoryNameMap() async {
    final categories = await _safeProductCategories();
    return {
      for (final category in categories)
        if (category['id'] != null && category['name'] != null)
          category['id'].toString(): category['name'].toString(),
    };
  }

  Future<void> _ensureCategoryExists(
    String categoryId,
    String categoryName,
  ) async {
    try {
      final existing = await _safeProductCategories();
      if (existing.any(
        (category) => category['id']?.toString() == categoryId,
      )) {
        return;
      }
      await _productService.createProductCategory({
        'id': categoryId,
        'name': categoryName,
        'sort_order': existing.length,
      });
    } catch (_) {
      // Older databases may not have product_categories yet. Product writes can
      // still proceed because the product row stores the category id in `tipe`.
    }
  }

  String _slugify(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }

  String _titleCaseWords(String value) {
    return value
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }
}
