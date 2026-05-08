/// Model untuk produk di menu kasir.
class Product {
  final String id;
  final String name;
  final String category;
  final String description;
  final int price;
  final int portionSize;
  final bool isAvailable;
  final bool isMix; // true jika produk bisa pilih bahan

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    this.portionSize = 1,
    this.isAvailable = true,
    this.isMix = false,
  });

  Product copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    int? price,
    int? portionSize,
    bool? isAvailable,
    bool? isMix,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      price: price ?? this.price,
      portionSize: portionSize ?? this.portionSize,
      isAvailable: isAvailable ?? this.isAvailable,
      isMix: isMix ?? this.isMix,
    );
  }
}
