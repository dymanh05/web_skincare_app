// lib/models/product.dart
class Product {
  final String id;
  final String name;
  final String price;
  final String origin;
  final String category;
  final String imageUrl;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.origin,
    required this.category,
    required this.imageUrl,
  });

  factory Product.fromMap(String id, Map<String, dynamic> data) {
    return Product(
      id: id,
      name: data['name']?.toString() ?? '',
      price: data['price']?.toString() ?? '0đ',
      origin: data['origin']?.toString() ?? '',
      category: data['category']?.toString() ?? '',
      imageUrl: data['imageUrl']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'origin': origin,
      'category': category,
      'imageUrl': imageUrl,
    };
  }
}