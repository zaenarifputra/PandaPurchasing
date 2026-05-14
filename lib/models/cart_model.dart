import 'package:freezed_annotation/freezed_annotation.dart';
import 'product_model.dart';

part 'cart_model.freezed.dart';
part 'cart_model.g.dart';

/// Cart Item Model
@freezed
class CartItem with _$CartItem {
  const factory CartItem({
    required Product product,
    @Default(1) int quantity,
    @Default([]) List<String> selectedBahan, // untuk mix products
    String? notes,
  }) = _CartItem;

  factory CartItem.fromJson(Map<String, dynamic> json) =>
      _$CartItemFromJson(json);
}

/// Helper extension untuk CartItem
extension CartItemX on CartItem {
  /// Total price untuk item ini
  int get totalPrice => product.price * quantity;

  /// Check if item is mix product
  bool get isMixProduct => product.isMix;

  /// Display name dengan bahan (jika mix)
  String get displayName {
    if (selectedBahan.isEmpty) {
      return product.name;
    }
    return '${product.name} (${selectedBahan.join(', ')})';
  }
}
