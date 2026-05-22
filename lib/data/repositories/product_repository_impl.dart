import 'product_repository.dart';
import '../../models/product_model.dart';
import '../services/product_service.dart';

/// Product Repository Implementation
///
/// Implementasi dari ProductRepository interface dengan Supabase.
class ProductRepositoryImpl implements ProductRepository {
  final ProductService _productService;

  ProductRepositoryImpl({required ProductService productService})
    : _productService = productService;

  @override
  Future<List<Product>> getProducts() async {
    try {
      final response = await _productService.getAllProducts();
      return response.map((json) => _mapToProduct(json)).toList();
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
      return _mapToProduct(response);
    } catch (e) {
      throw Exception('Gagal mengambil produk: ${e.toString()}');
    }
  }

  @override
  Future<List<Product>> getProductsByCategory(String categoryId) async {
    try {
      // categoryId di sini adalah tipe produk
      final response = await _productService.getProductsByType(categoryId);
      return response.map((json) => _mapToProduct(json)).toList();
    } catch (e) {
      throw Exception('Gagal mengambil produk: ${e.toString()}');
    }
  }

  @override
  Future<List<ProductCategory>> getCategories() async {
    try {
      // Return hardcoded categories based on database schema
      return [
        const ProductCategory(id: 'kukus_kecil', name: 'Dimsum Kukus Kecil'),
        const ProductCategory(id: 'kukus_besar', name: 'Dimsum Kukus Besar'),
        const ProductCategory(id: 'mentai', name: 'Dimsum Mentai'),
      ];
    } catch (e) {
      throw Exception('Gagal mengambil kategori: ${e.toString()}');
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
      final data = {
        'tipe': _mapTipeToDb(product.categoryId),
        'varian': _mapVarianToDb(product.name),
        'harga': product.price,
        'deskripsi': product.description,
        'is_active': product.isAvailable,
      };

      final response = await _productService.createProduct(data);
      return _mapToProduct(response);
    } catch (e) {
      throw Exception('Gagal membuat produk: ${e.toString()}');
    }
  }

  @override
  Future<Product> updateProduct(Product product) async {
    try {
      final id = int.parse(product.id);
      final data = {
        'tipe': _mapTipeToDb(product.categoryId),
        'varian': _mapVarianToDb(product.name),
        'harga': product.price,
        'deskripsi': product.description,
        'is_active': product.isAvailable,
      };

      final response = await _productService.updateProduct(id, data);
      return _mapToProduct(response);
    } catch (e) {
      throw Exception('Gagal update produk: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteProduct(String productId) async {
    try {
      final id = int.parse(productId);
      await _productService.deleteProduct(id);
    } catch (e) {
      throw Exception('Gagal menghapus produk: ${e.toString()}');
    }
  }

  // Helper method to map database response to Product model
  Product _mapToProduct(Map<String, dynamic> json) {
    final tipe = json['tipe'] as String;
    final varian = json['varian'] as String;
    final description = json['deskripsi']?.toString();

    return Product(
      id: json['id'].toString(),
      name: _formatProductName(tipe, varian),
      categoryId: tipe,
      categoryName: _formatTipeName(tipe),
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
      portionSize: _getPortionSize(tipe),
    );
  }

  String _formatProductName(String tipe, String varian) {
    if (varian == 'mix') {
      switch (tipe) {
        case 'kukus_kecil':
          return 'Mix Kukus Kecil';
        case 'kukus_besar':
          return 'Mix Kukus Besar';
        case 'mentai':
          return 'Mix Mentai';
      }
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
      default:
        return tipe;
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

  int _getPortionSize(String tipe) {
    switch (tipe) {
      case 'kukus_kecil':
        return 4;
      case 'kukus_besar':
        return 8;
      case 'mentai':
        return 4;
      default:
        return 1;
    }
  }

  String _mapTipeToDb(String categoryId) {
    // categoryId is already in database format (kukus_kecil, kukus_besar, mentai)
    return categoryId;
  }

  String _mapVarianToDb(String productName) {
    // Extract varian from product name
    if (productName.contains('Ayam Original')) return 'ayam_ori';
    if (productName.contains('Ayam Udang')) return 'ayam_udang';
    if (productName.contains('Smokebeef')) return 'smokebeef';
    if (productName.contains('Keju')) return 'keju';
    if (productName.contains('Nori')) return 'nori';
    if (productName.contains('Lumpia')) return 'lumpia';
    if (productName.contains('Mix')) return 'mix';
    return productName.trim().replaceAll(RegExp(r'\s+'), '_').toLowerCase();
  }
}
