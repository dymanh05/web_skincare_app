// lib/services/appointment_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/appointment.dart';

class AppointmentService {
  final _ref = FirebaseFirestore.instance.collection('appointments');

  Future<void> bookAppointment(Appointment appointment) => _ref.add(appointment.toMap());

  // Lịch hẹn của user hiện tại
  Stream<List<Appointment>> getMyAppointments() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _ref.where('userId', isEqualTo: uid).snapshots().map((snap) =>
        snap.docs.map((doc) => Appointment.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList());
  }

  // Tất cả lịch hẹn (cho Admin)
  Stream<List<Appointment>> getAllAppointments() {
    return _ref.snapshots().map((snap) =>
        snap.docs.map((doc) => Appointment.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList());
  }

  Future<void> updateStatus(String id, String status) => _ref.doc(id).update({'status': status});
  Future<void> cancelAppointment(String id) => _ref.doc(id).update({'status': 'Đã hủy'});
}