// lib/views/admin/manage_users_screen.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/views/admin/dashboard_screen.dart';
import 'package:web_skincare_app/views/admin/manage_products_screen.dart';
import 'package:web_skincare_app/views/admin/manage_orders_screen.dart';
import 'package:web_skincare_app/views/admin/manage_articles_screen.dart'; 
import 'package:web_skincare_app/views/admin/manage_spa_services_screen.dart'; // Đã thêm import màn hình quản lý dịch vụ
import 'package:web_skincare_app/views/admin/manage_appointments_screen.dart'; // Đã thêm import màn hình quản lý lịch hẹn
import 'package:web_skincare_app/views/auth/login_screen.dart';
import 'package:web_skincare_app/models/app_user.dart';
import 'package:web_skincare_app/services/auth_service.dart';

class ManageUsersScreen extends StatelessWidget {
  const ManageUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: AppColors.accent,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('QUẢN LÝ NGƯỜI DÙNG', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      drawer: _buildLocalAdminDrawer(context, 'user'),
      body: StreamBuilder<List<AppUser>>(
        stream: authService.getAllUsers(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final users = snapshot.data!;
          if (users.isEmpty) {
            return const Center(child: Text('Chưa có người dùng nào.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: users.map((u) => _buildUserCard(context, u, authService)).toList(),
          );
        },
      ),
    );
  }

  Widget _buildUserCard(BuildContext context, AppUser user, AuthService authService) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: user.role == 'admin' ? Colors.indigo : AppColors.primary,
          child: Icon(user.role == 'admin' ? Icons.admin_panel_settings : Icons.person, color: Colors.white),
        ),
        title: Text(user.name.isEmpty ? '(Chưa có tên)' : user.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            Text(
              user.role == 'admin' ? 'Quản trị viên' : 'Khách hàng',
              style: TextStyle(fontSize: 11, color: user.role == 'admin' ? Colors.indigo : Colors.teal, fontWeight: FontWeight.w600),
            ),
            if (user.isLocked)
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Text('Đã bị khóa', style: TextStyle(fontSize: 11, color: Colors.redAccent, fontWeight: FontWeight.bold)),
              ),
          ],
        ),
        trailing: user.role == 'admin'
            ? null // không cho khóa tài khoản admin
            : OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: user.isLocked ? Colors.teal : Colors.redAccent),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                onPressed: () async {
                  await authService.setUserLocked(user.uid, !user.isLocked);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(user.isLocked ? 'Đã mở khóa: ${user.email}' : 'Đã khóa: ${user.email}')),
                  );
                },
                child: Text(
                  user.isLocked ? 'Mở khóa' : 'Khóa',
                  style: TextStyle(color: user.isLocked ? Colors.teal : Colors.redAccent, fontSize: 11),
                ),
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
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageOrdersScreen()));
          }),
          _buildDrawerTile(context, Icons.people_alt_outlined, 'Quản lý người dùng', currentMenu == 'user', () {
            Navigator.pop(context);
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