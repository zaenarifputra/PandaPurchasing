class ProductCategory {
  final String id;
  final String name;
  final List<ProductVariant> variants;

  const ProductCategory({
    required this.id,
    required this.name,
    required this.variants,
  });
}

class ProductVariant {
  final String id;
  final String name;
  final String description; // e.g., "Isi 12 pcs" or "Isi 4 pcs"
  final int price;

  const ProductVariant({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
  });
}

// Mock Data
final List<ProductCategory> mockProductCategories = [
  ProductCategory(
    id: 'c1',
    name: 'Kukus Besar',
    variants: [
      ProductVariant(
        id: 'v1',
        name: 'Paket Keluarga',
        description: 'Isi 12 pcs',
        price: 42000,
      ),
      ProductVariant(
        id: 'v2',
        name: 'Paket Hemat Besar',
        description: 'Isi 8 pcs',
        price: 30000,
      ),
      ProductVariant(
        id: 'v3',
        name: 'Paket Puas',
        description: 'Isi 10 pcs',
        price: 36000,
      ),
    ],
  ),
  ProductCategory(
    id: 'c2',
    name: 'Mentai Series',
    variants: [
      ProductVariant(
        id: 'v4',
        name: 'Mentai Original',
        description: 'Isi 4 pcs',
        price: 22000,
      ),
      ProductVariant(
        id: 'v5',
        name: 'Mentai Spicy Deluxe',
        description: 'Isi 4 pcs',
        price: 25000,
      ),
      ProductVariant(
        id: 'v6',
        name: 'Mentai Cheese',
        description: 'Isi 4 pcs',
        price: 24000,
      ),
      ProductVariant(
        id: 'v7',
        name: 'Mentai Mayo',
        description: 'Isi 4 pcs',
        price: 23000,
      ),
      ProductVariant(
        id: 'v8',
        name: 'Mentai Seaweed',
        description: 'Isi 4 pcs',
        price: 23000,
      ),
    ],
  ),
  ProductCategory(
    id: 'c3',
    name: 'Ayam Original',
    variants: [
      ProductVariant(
        id: 'v9',
        name: 'Ayam Original Biasa',
        description: 'Isi 4 pcs',
        price: 18000,
      ),
    ],
  ),
];
