import 'package:flutter_test/flutter_test.dart';
import 'package:pandapurchasing/features/pekerja/providers/cart_provider.dart';
import 'package:pandapurchasing/models/product_model.dart';

void main() {
  group('CartNotifier Tests', () {
    test('updateQuantity targets the matching bahan selection', () {
      final notifier = CartNotifier();
      const product = Product(
        id: 'mix-1',
        name: 'Mix',
        categoryId: 'mix',
        categoryName: 'Dimsum Mix',
        description: 'Isi 4 pcs',
        price: 16000,
        isMix: true,
      );

      notifier.addItem(
        product,
        selectedBahan: ['Keju', 'Nori', 'Lumpia', 'Smokebeef'],
      );
      notifier.addItem(
        product,
        selectedBahan: ['Ayam Original', 'Ayam Udang', 'Keju', 'Nori'],
      );

      notifier.updateQuantity(
        product.id,
        3,
        selectedBahan: ['Ayam Udang', 'Nori', 'Keju', 'Ayam Original'],
      );

      expect(notifier.state.length, 2);
      expect(notifier.state[0].quantity, 1);
      expect(notifier.state[1].quantity, 3);
    });
  });
}
