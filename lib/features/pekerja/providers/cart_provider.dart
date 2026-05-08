import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';

/// Notifier untuk state keranjang belanja.
class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  /// Tambah produk ke keranjang. Jika sudah ada, tambah quantity.
  void addItem(Product product, {List<String> selectedBahan = const []}) {
    final index = state.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      // Produk sudah di cart, tambah quantity
      final updated = [...state];
      updated[index] = updated[index].copyWith(
        quantity: updated[index].quantity + 1,
      );
      state = updated;
    } else {
      state = [
        ...state,
        CartItem(product: product, selectedBahan: selectedBahan),
      ];
    }
  }

  /// Kurangi quantity. Hapus jika quantity menjadi 0.
  void decrementItem(String productId) {
    final index = state.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;

    if (state[index].quantity <= 1) {
      removeItem(productId);
    } else {
      final updated = [...state];
      updated[index] = updated[index].copyWith(
        quantity: updated[index].quantity - 1,
      );
      state = updated;
    }
  }

  /// Hapus produk dari keranjang
  void removeItem(String productId) {
    state = state.where((item) => item.product.id != productId).toList();
  }

  /// Ubah quantity secara langsung
  void updateQuantity(String productId, int qty) {
    if (qty <= 0) {
      removeItem(productId);
      return;
    }
    final index = state.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;
    final updated = [...state];
    updated[index] = updated[index].copyWith(quantity: qty);
    state = updated;
  }

  /// Kosongkan keranjang
  void clearCart() => state = [];
}

/// Provider utama untuk cart
final cartProvider =
    StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

/// Provider: total item di cart
final cartItemCountProvider = Provider<int>((ref) {
  return ref
      .watch(cartProvider)
      .fold(0, (sum, item) => sum + item.quantity);
});

/// Provider: total harga seluruh cart
final cartTotalPriceProvider = Provider<int>((ref) {
  return ref
      .watch(cartProvider)
      .fold(0, (sum, item) => sum + item.totalPrice);
});
