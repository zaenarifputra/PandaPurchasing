import 'product_model.dart';

/// Model untuk item di dalam keranjang belanja.
class CartItem {
  final Product product;
  final int quantity;
  final List<String> selectedBahan; // untuk produk mix

  const CartItem({
    required this.product,
    this.quantity = 1,
    this.selectedBahan = const [],
  });

  /// Total harga = harga produk × kuantitas
  int get totalPrice => product.price * quantity;

  CartItem copyWith({
    Product? product,
    int? quantity,
    List<String>? selectedBahan,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      selectedBahan: selectedBahan ?? this.selectedBahan,
    );
  }
}
