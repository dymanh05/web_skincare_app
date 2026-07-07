// lib/views/admin/manage_appointments_screen.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/models/appointment.dart';
import 'package:web_skincare_app/services/appointment_service.dart';
import 'package:web_skincare_app/views/admin/dashboard_screen.dart';
import 'package:web_skincare_app/views/admin/manage_products_screen.dart';
import 'package:web_skincare_app/views/admin/manage_orders_screen.dart';
import 'package:web_skincare_app/views/admin/manage_users_screen.dart';
import 'package:web_skincare_app/views/admin/manage_articles_screen.dart';
import 'package:web_skincare_app/views/admin/manage_spa_services_screen.dart';
import 'package:web_skincare_app/views/auth/login_screen.dart';

class ManageAppointmentsScreen extends StatelessWidget {
  const ManageAppointmentsScreen({super.key});

  String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} - ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Đã xác nhận': return Colors.blue;
      case 'Hoàn thành': return Colors.green;
      case 'Đã hủy': return Colors.redAccent;
      default: return Colors.amber;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appointmentService = AppointmentService();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: AppColors.accent,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('QUẢN LÝ LỊCH HẸN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      drawer: _buildAdminDrawer(context, 'appointment'),
      body: StreamBuilder<List<Appointment>>(
        stream: appointmentService.getAllAppointments(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final appointments = snapshot.data!..sort((a, b) => a.appointmentTime.compareTo(b.appointmentTime));
          if (appointments.isEmpty) {
            return const Center(child: Text('Chưa có lịch hẹn nào.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: appointments.map((a) => _buildAppointmentItem(context, a, appointmentService)).toList(),
          );
        },
      ),
    );
  }

  Widget _buildAppointmentItem(BuildContext context, Appointment a, AppointmentService service) {
    final color = _statusColor(a.status);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(a.serviceName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.accent)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                  child: Text(a.status, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
                )
              ],
            ),
            const Divider(height: 20),
            Text('Khách hàng: ${a.userName}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text('Thời gian: ${_formatDateTime(a.appointmentTime)}', style: const TextStyle(fontSize: 12)),
            if (a.note.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Ghi chú: ${a.note}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
            if (a.status == 'Chờ xác nhận') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 36,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
                        onPressed: () => service.updateStatus(a.id, 'Đã xác nhận'),
                        child: const Text('Xác nhận', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 36,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.redAccent), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
                        onPressed: () => service.cancelAppointment(a.id),
                        child: const Text('Hủy', style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
              ),
            ] else if (a.status == 'Đã xác nhận') ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 36,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
                  onPressed: () => service.updateStatus(a.id, 'Hoàn thành'),
                  child: const Text('Đánh dấu hoàn thành', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildAdminDrawer(BuildContext context, String currentMenu) {
    return Drawer(
      backgroundColor: AppColors.accent,
      child: Column(
        children: [
          const UserHeaderAdmin(),
          const SizedBox(height: 12),
          _buildDrawerTile(context, Icons.dashboard_outlined, 'Tổng quan doanh thu', currentMenu == 'dashboard', () {
            Navigator.pop(context);
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const DashboardScreen()));
          }),
          _buildDrawerTile(context, Icons.inventory_2_outlined, 'Quản lý sản phẩm', currentMenu == 'product', () {
            Navigator.pop(context);
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageProductsScreen()));
          }),
          _buildDrawerTile(context, Icons.shopping_bag_outlined, 'Quản lý đơn hàng', currentMenu == 'order', () {
            Navigator.pop(context);
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageOrdersScreen()));
          }),
          _buildDrawerTile(context, Icons.people_alt_outlined, 'Quản lý người dùng', currentMenu == 'user', () {
            Navigator.pop(context);
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageUsersScreen()));
          }),
          _buildDrawerTile(context, Icons.article_outlined, 'Quản lý bài viết', currentMenu == 'article', () {
            Navigator.pop(context);
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageArticlesScreen()));
          }),
          _buildDrawerTile(context, Icons.spa_outlined, 'Quản lý dịch vụ', currentMenu == 'spa_service', () {
            Navigator.pop(context);
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageSpaServicesScreen()));
          }),
          _buildDrawerTile(context, Icons.event_available_outlined, 'Quản lý lịch hẹn', currentMenu == 'appointment', () {
            Navigator.pop(context);
          }),
          const Spacer(),
          _buildDrawerTile(context, Icons.logout_rounded, 'Đăng xuất', false, () {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
          }),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildDrawerTile(BuildContext context, IconData icon, String title, bool isActive, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(color: isActive ? Colors.white.withOpacity(0.1) : Colors.transparent, borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        leading: Icon(icon, color: isActive ? AppColors.primary : Colors.white70, size: 20),
        title: Text(title, style: TextStyle(color: isActive ? Colors.white : Colors.white70, fontSize: 14, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
        onTap: onTap,
      ),
    );
  }
}