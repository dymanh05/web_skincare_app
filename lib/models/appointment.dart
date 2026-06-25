// lib/models/appointment.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Appointment {
  final String id;
  final String userId;
  final String userName;
  final String serviceId;
  final String serviceName;
  final DateTime appointmentTime;
  final String status; // 'Chờ xác nhận', 'Đã xác nhận', 'Đã hủy', 'Hoàn thành'
  final String note;
  final DateTime createdAt;

  Appointment({
    required this.id,
    required this.userId,
    required this.userName,
    required this.serviceId,
    required this.serviceName,
    required this.appointmentTime,
    required this.status,
    required this.note,
    required this.createdAt,
  });

  factory Appointment.fromMap(String id, Map<String, dynamic> data) {
    return Appointment(
      id: id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      serviceId: data['serviceId'] ?? '',
      serviceName: data['serviceName'] ?? '',
      appointmentTime: (data['appointmentTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] ?? 'Chờ xác nhận',
      note: data['note'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'appointmentTime': Timestamp.fromDate(appointmentTime),
      'status': status,
      'note': note,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}