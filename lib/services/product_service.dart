// lib/services/product_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Đã thêm import theo hướng dẫn
import '../models/product.dart';

class ProductService {
  final CollectionReference _ref = FirebaseFirestore.instance.collection('products');
  final _auth = FirebaseAuth.instance; // Đã thêm thực thể FirebaseAuth

  Stream<List<Product>> getProducts() {
    return _ref.snapshots().map((snap) => snap.docs
        .map((doc) => Product.fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .toList());
  }

  Future<void> addProduct(Product p) => _ref.add(p.toMap());
  Future<void> updateProduct(String id, Product p) => _ref.doc(id).update(p.toMap());
  Future<void> deleteProduct(String id) => _ref.doc(id).delete();

  // Lấy danh sách ID các sản phẩm đã yêu thích dưới dạng Stream
  Stream<List<String>> getFavoriteIds() {
    final uid = _auth.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .snapshots()
        .map((snap) => snap.docs.map((doc) => doc.id).toList());
  }

  // Bật/tắt trạng thái yêu thích của sản phẩm
  Future<void> toggleFavorite(String productId) async {
    final uid = _auth.currentUser!.uid;
    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(productId);
    
    final doc = await ref.get();
    if (doc.exists) {
      await ref.delete();
    } else {
      await ref.set({'addedAt': FieldValue.serverTimestamp()});
    }
  }
}