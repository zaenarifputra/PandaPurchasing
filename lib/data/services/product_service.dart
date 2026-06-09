import 'supabase_service.dart';

/// Product Service
///
/// Service untuk handle operasi CRUD produk.
class ProductService {
  final SupabaseService _supabaseService;

  ProductService({required SupabaseService supabaseService})
    : _supabaseService = supabaseService;

  /// Get all products (display menu items only)
  Future<List<Map<String, dynamic>>> getAllProducts() async {
    try {
      final response = await _supabaseService.client
          .from('produk')
          .select()
          .eq('is_active', true)
          .eq('is_display_menu', true)
          .order('tipe')
          .order('varian');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      // Fallback: if is_display_menu column doesn't exist yet (pre-migration),
      // retry without the filter.
      try {
        final response = await _supabaseService.client
            .from('produk')
            .select()
            .eq('is_active', true)
            .order('tipe')
            .order('varian');
        return List<Map<String, dynamic>>.from(response);
      } catch (_) {
        rethrow;
      }
    }
  }

  /// Count active products for menu limit validation.
  Future<int> countActiveProducts() async {
    try {
      final response = await _supabaseService.client
          .from('produk')
          .select('id')
          .eq('is_active', true)
          .eq('is_display_menu', true);
      return List<Map<String, dynamic>>.from(response).length;
    } catch (e) {
      try {
        final response = await _supabaseService.client
            .from('produk')
            .select('id')
            .eq('is_active', true);
        return List<Map<String, dynamic>>.from(response).length;
      } catch (_) {
        rethrow;
      }
    }
  }

  /// Get persisted menu categories.
  Future<List<Map<String, dynamic>>> getProductCategories() async {
    try {
      final response = await _supabaseService.client
          .from('product_categories')
          .select()
          .order('sort_order')
          .order('name');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Get product by ID
  Future<Map<String, dynamic>?> getProductById(int productId) async {
    try {
      final response =
          await _supabaseService.client
              .from('produk')
              .select()
              .eq('id', productId)
              .maybeSingle();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get products by type
  Future<List<Map<String, dynamic>>> getProductsByType(String tipe) async {
    try {
      final response = await _supabaseService.client
          .from('produk')
          .select()
          .eq('tipe', tipe)
          .eq('is_active', true)
          .order('varian');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Get products by variant
  Future<List<Map<String, dynamic>>> getProductsByVariant(String varian) async {
    try {
      final response = await _supabaseService.client
          .from('produk')
          .select()
          .eq('varian', varian)
          .eq('is_active', true)
          .order('tipe');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Count active products that use a variant/stock key.
  Future<int> countActiveProductsByVariant(String varian) async {
    try {
      final response = await _supabaseService.client
          .from('produk')
          .select('id')
          .eq('varian', varian)
          .eq('is_active', true);
      return List<Map<String, dynamic>>.from(response).length;
    } catch (e) {
      rethrow;
    }
  }

  /// Create new product (Owner only)
  Future<Map<String, dynamic>> createProduct(
    Map<String, dynamic> productData,
  ) async {
    try {
      final response =
          await _supabaseService.client
              .from('produk')
              .insert(productData)
              .select()
              .single();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Create product category.
  Future<Map<String, dynamic>> createProductCategory(
    Map<String, dynamic> categoryData,
  ) async {
    try {
      final response =
          await _supabaseService.client
              .from('product_categories')
              .insert(categoryData)
              .select()
              .single();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Update product (Owner only)
  Future<Map<String, dynamic>> updateProduct(
    int productId,
    Map<String, dynamic> productData,
  ) async {
    try {
      final response =
          await _supabaseService.client
              .from('produk')
              .update(productData)
              .eq('id', productId)
              .select()
              .single();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Update product category metadata.
  Future<Map<String, dynamic>> updateProductCategory(
    String categoryId,
    Map<String, dynamic> categoryData,
  ) async {
    try {
      final response =
          await _supabaseService.client
              .from('product_categories')
              .update(categoryData)
              .eq('id', categoryId)
              .select()
              .single();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Move all active products from one category id to another.
  Future<void> updateProductsCategory(
    String oldCategoryId,
    String newCategoryId,
  ) async {
    try {
      await _supabaseService.client
          .from('produk')
          .update({'tipe': newCategoryId})
          .eq('tipe', oldCategoryId);
    } catch (e) {
      rethrow;
    }
  }

  /// Soft delete product (Owner only)
  Future<void> deleteProduct(int productId) async {
    try {
      await _supabaseService.client
          .from('produk')
          .update({'is_active': false})
          .eq('id', productId);
    } catch (e) {
      rethrow;
    }
  }

  /// Delete product category.
  Future<void> deleteProductCategory(String categoryId) async {
    try {
      await _supabaseService.client
          .from('product_categories')
          .delete()
          .eq('id', categoryId);
    } catch (e) {
      rethrow;
    }
  }

  /// Activate product (Owner only)
  Future<void> activateProduct(int productId) async {
    try {
      await _supabaseService.client
          .from('produk')
          .update({'is_active': true})
          .eq('id', productId);
    } catch (e) {
      rethrow;
    }
  }
}
