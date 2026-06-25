// lib/models/cart_item.dart
class CartItem {
  final String productId;
  final String name;
  final String price; // dạng "350.000đ"
  final String imageUrl;
  final int quantity;

  CartItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.quantity,
  });

  factory CartItem.fromMap(String id, Map<String, dynamic> data) {
    return CartItem(
      productId: id,
      name: data['name'] ?? '',
      price: data['price']?.toString() ?? '0',
      imageUrl: data['imageUrl'] ?? '',
      quantity: data['quantity'] ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'quantity': quantity,
    };
  }

  // Lấy giá trị số từ chuỗi "350.000đ" -> 350000
  int get priceValue {
    final digits = price.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.isEmpty ? 0 : int.parse(digits);
  }

  int get totalPrice => priceValue * quantity;
}