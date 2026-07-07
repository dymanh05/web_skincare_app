// lib/views/admin/manage_orders_screen.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/views/admin/dashboard_screen.dart';
import 'package:web_skincare_app/views/admin/manage_products_screen.dart';
import 'package:web_skincare_app/views/admin/manage_users_screen.dart';
import 'package:web_skincare_app/views/admin/manage_articles_screen.dart'; 
import 'package:web_skincare_app/views/admin/manage_spa_services_screen.dart'; // Đã thêm import quản lý dịch vụ
import 'package:web_skincare_app/views/admin/manage_appointments_screen.dart'; // Đã thêm import quản lý lịch hẹn
import 'package:web_skincare_app/views/auth/login_screen.dart';
import 'package:web_skincare_app/models/order.dart';
import 'package:web_skincare_app/services/order_service.dart';

class ManageOrdersScreen extends StatelessWidget {
  const ManageOrdersScreen({super.key});

  String _formatCurrency(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i != 0 && (str.length - i) % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
    }
    return '${buffer.toString()}đ';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Đã giao':
        return Colors.green;
      case 'Đã hủy':
        return Colors.redAccent;
      default:
        return Colors.amber;
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderService = OrderService();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: AppColors.accent,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('QUẢN LÝ ĐƠN HÀNG', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      drawer: _buildLocalAdminDrawer(context, 'order'),
      body: StreamBuilder<List<AppOrder>>(
        stream: orderService.getAllOrders(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snapshot.data!..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          if (orders.isEmpty) {
            return const Center(child: Text('Chưa có đơn hàng nào.'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: orders.map((order) => _buildOrderItem(context, order, orderService)).toList(),
          );
        },
      ),
    );
  }

  Widget _buildOrderItem(BuildContext context, AppOrder order, OrderService orderService) {
    final statusColor = _statusColor(order.status);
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
                Text(
                  '#${order.id.substring(0, order.id.length > 6 ? 6 : order.id.length).toUpperCase()}',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark, fontSize: 15),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                  child: Text(order.status, style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold)),
                )
              ],
            ),
            const Divider(height: 20),
            ...order.items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text('${item.name} x${item.quantity}', style: const TextStyle(fontSize: 12, color: AppColors.textDark)),
                )),
            const SizedBox(height: 6),
            Text('Tổng tiền: ${_formatCurrency(order.total)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            if (order.status == 'Chờ duyệt') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 38,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
                        onPressed: () async {
                          await orderService.updateStatus(order.id, 'Đã giao');
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Đã duyệt đơn #${order.id.substring(0, 6)} thành công!')),
                          );
                        },
                        child: const Text('Phê duyệt', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 38,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.redAccent),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                        onPressed: () async {
                          await orderService.updateStatus(order.id, 'Đã hủy');
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Đã hủy đơn #${order.id.substring(0, 6)}.')),
                          );
                        },
                        child: const Text('Hủy đơn', style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
              )
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildLocalAdminDrawer(BuildContext context, String currentMenu) {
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
          }),
          _buildDrawerTile(context, Icons.people_alt_outlined, 'Quản lý người dùng', currentMenu == 'user', () {
            Navigator.pop(context);
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageUsersScreen()));
          }),
          _buildDrawerTile(context, Icons.article_outlined, 'Quản lý bài viết', currentMenu == 'article', () {
            Navigator.pop(context);
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageArticlesScreen()));
          }),
          // Đã thêm mục Quản lý dịch vụ vào Drawer
          _buildDrawerTile(context, Icons.design_services_outlined, 'Quản lý dịch vụ', currentMenu == 'service', () {
            Navigator.pop(context);
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageSpaServicesScreen()));
          }),
          // Đã thêm mục Quản lý lịch hẹn vào Drawer
          _buildDrawerTile(context, Icons.calendar_month_outlined, 'Quản lý lịch hẹn', currentMenu == 'appointment', () {
            Navigator.pop(context);
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageAppointmentsScreen()));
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