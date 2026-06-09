import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'product_repository.dart';
import '../../models/product_model.dart';
import '../../mock/data/product_mock_data.dart';
import '../../core/exceptions/app_exception.dart';

/// Product Repository Mock Implementation
///
/// Mock implementation dengan in-memory storage untuk functional CRUD.
class ProductRepositoryMock implements ProductRepository {
  // ⭐ In-memory storage
  static List<Product> _products = [...mockProducts];
  static List<ProductCategory> _categories = [...mockProductCategories];
  final _uuid = const Uuid();

  // Simulate network delay
  Future<void> _simulateDelay() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<List<Product>> getProducts() async {
    await _simulateDelay();
    return List.from(_products); // Return copy
  }

  @override
  Future<List<Product>> getProductsByCategory(String categoryId) async {
    await _simulateDelay();
    return _products.where((p) => p.categoryId == categoryId).toList();
  }

  @override
  Future<Product> getProductById(String id) async {
    await _simulateDelay();

    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (e) {
      throw NotFoundException('Product dengan ID $id tidak ditemukan');
    }
  }

  @override
  Future<List<ProductCategory>> getCategories() async {
    await _simulateDelay();
    return List.from(_categories);
  }

  @override
  Future<ProductCategory> createCategory(String name) async {
    await _simulateDelay();
    if (_categories.length >= 10) {
      throw ValidationException('Kategori menu maksimal 10 kategori');
    }

    final category = ProductCategory(id: _slugify(name), name: name);
    if (_categories.any((item) => item.id == category.id)) {
      throw ValidationException('Kategori $name sudah ada');
    }

    _categories.add(category);
    return category;
  }

  @override
  Future<ProductCategory> updateCategory(
    ProductCategory category,
    String name,
  ) async {
    await _simulateDelay();
    final index = _categories.indexWhere((item) => item.id == category.id);
    if (index == -1) {
      throw NotFoundException('Kategori ${category.name} tidak ditemukan');
    }

    final updated = ProductCategory(id: category.id, name: name);
    _categories[index] = updated;
    _products =
        _products
            .map(
              (product) =>
                  product.categoryId == category.id
                      ? product.copyWith(
                        categoryId: updated.id,
                        categoryName: updated.name,
                      )
                      : product,
            )
            .toList();
    return updated;
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    await _simulateDelay();
    if (_products.any((product) => product.categoryId == categoryId)) {
      throw ValidationException('Kategori masih memiliki produk');
    }
    _categories.removeWhere((category) => category.id == categoryId);
  }

  @override
  Future<List<Product>> searchProducts(String query) async {
    await _simulateDelay();

    if (query.isEmpty) return List.from(_products);

    final lowerQuery = query.toLowerCase();
    return _products.where((p) {
      return p.name.toLowerCase().contains(lowerQuery) ||
          p.description.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  @override
  Future<void> updateProductAvailability(String id, bool isAvailable) async {
    await _simulateDelay();

    final index = _products.indexWhere((p) => p.id == id);
    if (index == -1) {
      throw NotFoundException('Product dengan ID $id tidak ditemukan');
    }

    _products[index] = _products[index].copyWith(isAvailable: isAvailable);

    debugPrint(
      '✅ Product availability updated: ${_products[index].name} → $isAvailable',
    );
  }

  @override
  Future<Product> createProduct(Product product) async {
    await _simulateDelay();

    // Generate ID if not provided
    final newProduct = product.copyWith(
      id: product.id.isEmpty ? _uuid.v4() : product.id,
    );

    // Add to memory
    _products.add(newProduct);

    debugPrint('✅ Product created: ${newProduct.name}');
    return newProduct;
  }

  @override
  Future<Product> updateProduct(Product product) async {
    await _simulateDelay();

    final index = _products.indexWhere((p) => p.id == product.id);
    if (index == -1) {
      throw NotFoundException(
        'Product dengan ID ${product.id} tidak ditemukan',
      );
    }

    // Update in memory
    _products[index] = product;

    debugPrint('✅ Product updated: ${product.name}');
    return _products[index];
  }

  @override
  Future<void> deleteProduct(String id) async {
    await _simulateDelay();

    final index = _products.indexWhere((p) => p.id == id);
    if (index == -1) {
      throw NotFoundException('Product dengan ID $id tidak ditemukan');
    }

    final product = _products[index];
    _products.removeAt(index);

    debugPrint('✅ Product deleted: ${product.name}');
  }

  // ⭐ Helper: Reset to initial data
  static void reset() {
    _products = [...mockProducts];
    _categories = [...mockProductCategories];
    debugPrint('🔄 Products reset to initial data');
  }

  String _slugify(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }
}
