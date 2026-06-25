import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductService {
  final CollectionReference _ref =
      FirebaseFirestore.instance.collection('products');

  Stream<List<Product>> getProducts() {
    return _ref.snapshots().map((snap) => snap.docs
        .map((doc) => Product.fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .toList());
  }

  Future<void> addProduct(Product p) => _ref.add(p.toMap());
  Future<void> updateProduct(String id, Product p) => _ref.doc(id).update(p.toMap());
  Future<void> deleteProduct(String id) => _ref.doc(id).delete();
}