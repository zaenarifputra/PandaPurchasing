import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_model.freezed.dart';
part 'product_model.g.dart';

/// Product Category Model
@freezed
class ProductCategory with _$ProductCategory {
  const factory ProductCategory({
    required String id,
    required String name,
    @Default([]) List<Product> products,
  }) = _ProductCategory;

  factory ProductCategory.fromJson(Map<String, dynamic> json) =>
      _$ProductCategoryFromJson(json);
}

/// Product Model
@freezed
class Product with _$Product {
  const factory Product({
    required String id,
    required String name,
    required String categoryId,
    required String categoryName,
    required String description, // e.g., "Isi 4 pcs"
    required int price, // dalam Rupiah (int)
    @Default(1) int portionSize,
    @Default('porsi') String stockUnit,
    @Default('Dimsum') String stockCategory,
    @Default(true) bool isAvailable,
    @Default(false) bool isMix, // true jika bisa pilih bahan
    @Default([]) List<String> availableBahan, // untuk mix products
    String? imageUrl,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);
}

/// Helper extension untuk Product
extension ProductX on Product {
  /// Format harga untuk display
  String get formattedPrice =>
      'Rp ${price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';

  /// Check if product is in stock
  bool get inStock => isAvailable;
}
