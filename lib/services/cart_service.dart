// lib/services/cart_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartService {
  final _auth = FirebaseAuth.instance;

  CollectionReference get _cartRef {
    final uid = _auth.currentUser!.uid;
    return FirebaseFirestore.instance.collection('carts').doc(uid).collection('items');
  }

  Stream<List<CartItem>> getCartItems() {
    return _cartRef.snapshots().map((snap) => snap.docs
        .map((doc) => CartItem.fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .toList());
  }

  Future<void> addToCart(Product product) async {
    final docRef = _cartRef.doc(product.id);
    final doc = await docRef.get();
    if (doc.exists) {
      final current = doc.data() as Map<String, dynamic>;
      await docRef.update({'quantity': (current['quantity'] ?? 1) + 1});
    } else {
      await docRef.set({
        'name': product.name,
        'price': product.price,
        'imageUrl': product.imageUrl,
        'quantity': 1,
      });
    }
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    if (quantity <= 0) {
      await removeFromCart(productId);
    } else {
      await _cartRef.doc(productId).update({'quantity': quantity});
    }
  }

  Future<void> removeFromCart(String productId) => _cartRef.doc(productId).delete();

  Future<void> clearCart() async {
    final snap = await _cartRef.get();
    for (var doc in snap.docs) {
      await doc.reference.delete();
    }
  }
}