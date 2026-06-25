// lib/models/order.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item.dart';

class AppOrder {
  final String id;
  final String userId;
  final List<CartItem> items;
  final int total;
  final String status; // 'Chờ duyệt', 'Đã giao', 'Đã hủy'
  final DateTime createdAt;

  AppOrder({
    required this.id,
    required this.userId,
    required this.items,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  factory AppOrder.fromMap(String id, Map<String, dynamic> data) {
    return AppOrder(
      id: id,
      userId: data['userId'] ?? '',
      items: (data['items'] as List<dynamic>? ?? [])
          .map((e) => CartItem(
                productId: e['productId'] ?? '',
                name: e['name'] ?? '',
                price: e['price']?.toString() ?? '0',
                imageUrl: e['imageUrl'] ?? '',
                quantity: e['quantity'] ?? 1,
              ))
          .toList(),
      total: data['total'] ?? 0,
      status: data['status'] ?? 'Chờ duyệt',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'items': items.map((e) => {
            'productId': e.productId,
            'name': e.name,
            'price': e.price,
            'imageUrl': e.imageUrl,
            'quantity': e.quantity,
          }).toList(),
      'total': total,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}