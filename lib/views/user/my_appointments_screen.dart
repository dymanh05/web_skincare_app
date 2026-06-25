// lib/views/user/my_appointments_screen.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/models/appointment.dart';
import 'package:web_skincare_app/services/appointment_service.dart';

class MyAppointmentsScreen extends StatelessWidget {
  const MyAppointmentsScreen({super.key});

  Color _statusColor(String status) {
    switch (status) {
      case 'Đã xác nhận': return Colors.blue;
      case 'Hoàn thành': return Colors.green;
      case 'Đã hủy': return Colors.redAccent;
      default: return Colors.amber;
    }
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} - ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.accent, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('LỊCH HẸN CỦA TÔI', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 15)),
        centerTitle: true,
      ),
      body: StreamBuilder<List<Appointment>>(
        stream: AppointmentService().getMyAppointments(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final appointments = snapshot.data!..sort((a, b) => b.appointmentTime.compareTo(a.appointmentTime));
          if (appointments.isEmpty) {
            return const Center(child: Text('Bạn chưa có lịch hẹn nào.', style: TextStyle(color: Colors.grey)));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: appointments.map((a) {
              final color = _statusColor(a.status);
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade100)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(a.serviceName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.accent)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(6)),
                            child: Text(a.status, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
                          )
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        children: [
                          const Icon(Icons.event_outlined, size: 14, color: Colors.grey),
                          const SizedBox(width: 6),
                          Text(_formatDateTime(a.appointmentTime), style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                      if (a.note.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text('Ghi chú: ${a.note}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}