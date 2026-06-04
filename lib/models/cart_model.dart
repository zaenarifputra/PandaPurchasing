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
    String? catatan,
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
    if (!product.isMix) {
      return product.name;
    }
    final prep = catatan != null ? ' ($catatan)' : '';
    if (selectedBahan.isEmpty) {
      return '${product.name}$prep';
    }
    return '${product.name}$prep (${_formatSelectedBahan(selectedBahan)})';
  }

  String _formatSelectedBahan(List<String> bahan) {
    final counts = <String, int>{};
    for (final item in bahan) {
      counts[item] = (counts[item] ?? 0) + 1;
    }
    return counts.entries
        .map(
          (entry) =>
              entry.value > 1 ? '${entry.key} x${entry.value}' : entry.key,
        )
        .join(', ');
  }
}
