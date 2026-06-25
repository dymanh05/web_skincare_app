// lib/services/order_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/order.dart';

class OrderService {
  final _ref = FirebaseFirestore.instance.collection('orders');
  final _auth = FirebaseAuth.instance;

  Future<void> createOrder(AppOrder order) => _ref.add(order.toMap());

  // Lịch sử đơn hàng của user hiện tại
  Stream<List<AppOrder>> getMyOrders() {
    final uid = _auth.currentUser!.uid;
    return _ref.where('userId', isEqualTo: uid).snapshots().map((snap) =>
        snap.docs.map((doc) => AppOrder.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList());
  }

  // Tất cả đơn hàng (cho Admin)
  Stream<List<AppOrder>> getAllOrders() {
    return _ref.snapshots().map((snap) =>
        snap.docs.map((doc) => AppOrder.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList());
  }

  Future<void> updateStatus(String orderId, String status) =>
      _ref.doc(orderId).update({'status': status});
}