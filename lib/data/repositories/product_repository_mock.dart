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
}
