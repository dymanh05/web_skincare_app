// lib/services/spa_service_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/spa_service.dart';

class SpaServiceService {
  final _ref = FirebaseFirestore.instance.collection('services');

  Stream<List<SpaService>> getServices() {
    return _ref.snapshots().map((snap) =>
        snap.docs.map((doc) => SpaService.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList());
  }

  Future<void> addService(SpaService s) => _ref.add(s.toMap());
  Future<void> updateService(String id, SpaService s) => _ref.doc(id).update(s.toMap());
  Future<void> deleteService(String id) => _ref.doc(id).delete();
}