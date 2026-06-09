import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/cart_model.dart';
import '../../../models/product_model.dart';

/// Notifier untuk state keranjang belanja.
class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  /// Tambah produk ke keranjang. Jika sudah ada, tambah quantity.
  void addItem(Product product, {List<String> selectedBahan = const [], String? catatan}) {
    final normalizedSelection = [...selectedBahan]..sort();
    final index = state.indexWhere(
      (item) =>
          item.product.id == product.id &&
          item.catatan == catatan &&
          _sameSelection(item.selectedBahan, normalizedSelection),
    );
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
        CartItem(product: product, selectedBahan: normalizedSelection, catatan: catatan),
      ];
    }
  }

  bool _sameSelection(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    final sortedA = [...a]..sort();
    final sortedB = [...b]..sort();
    for (var i = 0; i < sortedA.length; i++) {
      if (sortedA[i] != sortedB[i]) return false;
    }
    return true;
  }

  /// Kurangi quantity. Hapus jika quantity menjadi 0.
  void decrementItem(String productId, {String? catatan, List<String>? selectedBahan}) {
    final index = state.indexWhere((item) =>
        item.product.id == productId &&
        item.catatan == catatan &&
        (selectedBahan == null || _sameSelection(item.selectedBahan, selectedBahan)));
    if (index < 0) return;

    if (state[index].quantity <= 1) {
      removeItem(productId, catatan: catatan, selectedBahan: selectedBahan);
    } else {
      final updated = [...state];
      updated[index] = updated[index].copyWith(
        quantity: updated[index].quantity - 1,
      );
      state = updated;
    }
  }

  /// Hapus produk dari keranjang
  void removeItem(String productId, {String? catatan, List<String>? selectedBahan}) {
    state = state.where((item) =>
        !(item.product.id == productId &&
          item.catatan == catatan &&
          (selectedBahan == null || _sameSelection(item.selectedBahan, selectedBahan)))).toList();
  }

  /// Ubah quantity secara langsung
  void updateQuantity(
    String productId,
    int qty, {
    String? catatan,
    List<String>? selectedBahan,
  }) {
    if (qty <= 0) {
      removeItem(productId, catatan: catatan, selectedBahan: selectedBahan);
      return;
    }
    final index = state.indexWhere(
      (item) =>
          item.product.id == productId &&
          item.catatan == catatan &&
          (selectedBahan == null ||
              _sameSelection(item.selectedBahan, selectedBahan)),
    );
    if (index < 0) return;
    final updated = [...state];
    updated[index] = updated[index].copyWith(quantity: qty);
    state = updated;
  }

  /// Kosongkan keranjang
  void clearCart() => state = [];
}

/// Provider utama untuk cart
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

/// Provider: total item di cart
final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).fold(0, (sum, item) => sum + item.quantity);
});

/// Provider: total harga seluruh cart
final cartTotalPriceProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).fold(0, (sum, item) => sum + item.totalPrice);
});
