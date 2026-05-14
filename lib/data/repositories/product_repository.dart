import '../../models/product_model.dart';

/// Product Repository Interface
///
/// Interface untuk product repository.
/// Mendefinisikan contract untuk product operations.
abstract class ProductRepository {
  /// Get all products
  Future<List<Product>> getProducts();

  /// Get products by category
  Future<List<Product>> getProductsByCategory(String categoryId);

  /// Get product by ID
  Future<Product> getProductById(String id);

  /// Get all categories
  Future<List<ProductCategory>> getCategories();

  /// Search products
  Future<List<Product>> searchProducts(String query);

  /// Update product availability
  Future<void> updateProductAvailability(String id, bool isAvailable);

  /// Create new product
  Future<Product> createProduct(Product product);

  /// Update product
  Future<Product> updateProduct(Product product);

  /// Delete product
  Future<void> deleteProduct(String id);
}
