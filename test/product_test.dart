import 'package:flutter_test/flutter_test.dart';
import 'package:pandapurchasing/models/product_model.dart';

void main() {
  group('Product & ProductCategory Tests', () {
    test('JSON serialization & deserialization', () {
      final json = {
        'id': 'prod-100',
        'name': 'Dimsum Mentai',
        'categoryId': 'cat-1',
        'categoryName': 'Mentai Series',
        'description': 'Isi 4 pcs dengan saus mentai gurih',
        'price': 18000,
        'portionSize': 4,
        'isAvailable': true,
        'isMix': false,
        'availableBahan': [],
      };

      final product = Product.fromJson(json);
      expect(product.id, 'prod-100');
      expect(product.name, 'Dimsum Mentai');
      expect(product.categoryId, 'cat-1');
      expect(product.categoryName, 'Mentai Series');
      expect(product.description, 'Isi 4 pcs dengan saus mentai gurih');
      expect(product.price, 18000);
      expect(product.portionSize, 4);
      expect(product.isAvailable, isTrue);
      expect(product.isMix, isFalse);
      expect(product.availableBahan, isEmpty);

      final serialized = product.toJson();
      expect(serialized['id'], 'prod-100');
      expect(serialized['price'], 18000);
    });

    test('Helper extensions output formatted prices', () {
      const product1 = Product(
        id: '1',
        name: 'Dimsum Ori',
        categoryId: 'cat-1',
        categoryName: 'Ori',
        description: 'Isi 4 pcs',
        price: 15000,
        isAvailable: true,
      );
      expect(product1.formattedPrice, 'Rp 15.000');
      expect(product1.inStock, isTrue);

      final product2 = product1.copyWith(price: 1250500, isAvailable: false);
      expect(product2.formattedPrice, 'Rp 1.250.500');
      expect(product2.inStock, isFalse);
    });

    test('ProductCategory correctly encapsulates list of products', () {
      const product = Product(
        id: '1',
        name: 'Dimsum Ori',
        categoryId: 'cat-1',
        categoryName: 'Ori',
        description: 'Isi 4 pcs',
        price: 15000,
      );

      final category = ProductCategory(
        id: 'cat-1',
        name: 'Original Series',
        products: [product],
      );

      expect(category.products.length, 1);
      expect(category.products[0].name, 'Dimsum Ori');
    });
  });
}
