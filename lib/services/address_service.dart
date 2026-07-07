// lib/services/address_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/address.dart';

class AddressService {
  CollectionReference get _ref {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('addresses');
  }

  Stream<List<Address>> getAddresses() {
    return _ref.snapshots().map((snap) => snap.docs
        .map((doc) => Address.fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .toList());
  }

  Future<void> addAddress(Address a) => _ref.add(a.toMap());

  Future<void> updateAddress(String id, Address a) => _ref.doc(id).update(a.toMap());

  Future<void> deleteAddress(String id) => _ref.doc(id).delete();

  Future<void> setDefault(String id) async {
    final snap = await _ref.get();
    for (var doc in snap.docs) {
      await doc.reference.update({'isDefault': doc.id == id});
    }
  }
}