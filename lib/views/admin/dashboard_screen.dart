// lib/views/admin/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/views/admin/manage_products_screen.dart';
import 'package:web_skincare_app/views/admin/manage_orders_screen.dart';
import 'package:web_skincare_app/views/admin/manage_users_screen.dart';
import 'package:web_skincare_app/views/admin/manage_articles_screen.dart'; 
import 'package:web_skincare_app/views/auth/login_screen.dart';
import 'package:web_skincare_app/views/admin/manage_spa_services_screen.dart'; // Import quản lý dịch vụ
import 'package:web_skincare_app/views/admin/manage_appointments_screen.dart'; // Import quản lý lịch hẹn

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      
      // ================= APPBAR CHUẨN MOBILE =================
      appBar: AppBar(
        backgroundColor: AppColors.accent,
        iconTheme: const IconThemeData(color: Colors.white), 
        title: const Text('GLOW ADMIN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),

      // ================= MENU ĐIỀU HƯỚNG TRƯỢT (DRAWER) CHO ĐIỆN THOẠI =================
      drawer: Drawer(
        backgroundColor: AppColors.accent,
        child: Column(
          children: [
            const UserHeaderAdmin(), 
            const SizedBox(height: 12),
            _buildDrawerItem(context, Icons.dashboard_outlined, 'Tổng quan doanh thu', true, () {
              Navigator.pop(context); 
            }),
            _buildDrawerItem(context, Icons.inventory_2_outlined, 'Quản lý sản phẩm', false, () {
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageProductsScreen()));
            }),
            _buildDrawerItem(context, Icons.shopping_bag_outlined, 'Quản lý đơn hàng', false, () {
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageOrdersScreen()));
            }),
            _buildDrawerItem(context, Icons.people_alt_outlined, 'Quản lý người dùng', false, () {
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageUsersScreen()));
            }),
            _buildDrawerItem(context, Icons.article_outlined, 'Quản lý bài viết', false, () {
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageArticlesScreen()));
            }),
            // Đã chèn thêm mục Quản lý dịch vụ vào đây
            _buildDrawerItem(context, Icons.design_services_outlined, 'Quản lý dịch vụ', false, () {
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageSpaServicesScreen()));
            }),
            // Đã chèn thêm mục Quản lý lịch hẹn vào đây
            _buildDrawerItem(context, Icons.calendar_month_outlined, 'Quản lý lịch hẹn', false, () {
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageAppointmentsScreen()));
            }),
            const Spacer(),
            _buildDrawerItem(context, Icons.logout_rounded, 'Đăng xuất', false, () {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
            }),
            const SizedBox(height: 20),
          ],
        ),
      ),

      // ================= NỘI DUNG CHÍNH (XẾP DỌC CHUẨN MOBILE) =================
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16), 
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('BẢNG ĐIỀU KHIỂN', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.accent)),
            const SizedBox(height: 16),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.4, 
              children: [
                _buildMobileStatCard('DOANH THU', '14.85M', Icons.monetization_on, const Color(0xFF2ECC71)),
                _buildMobileStatCard('ĐƠN MỚI', '24 Đơn', Icons.shopping_cart, const Color(0xFF3498DB)),
                _buildMobileStatCard('KHO HÀNG', '152 SP', Icons.storage, Colors.orange),
                _buildMobileStatCard('USER MỚI', '+48 Khách', Icons.person_add, Colors.purple),
              ],
            ),
            const SizedBox(height: 24),

            const Text('ĐƠN HÀNG CHỜ DUYỆT', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.accent)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white, 
                borderRadius: BorderRadius.circular(12), 
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  _buildMobileOrderRow('#GLW_9921', 'Nguyễn Thử Nghiệm', '350.000đ'),
                  _buildMobileOrderRow('#GLW_9922', 'Trần Khách Hàng', '560.000đ'),
                  _buildMobileOrderRow('#GLW_9923', 'Lê Hoàng Skincare', '420.000đ'),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(BuildContext context, IconData icon, String title, bool isActive, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: isActive ? Colors.white.withOpacity(0.1) : Colors.transparent, 
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(icon, color: isActive ? AppColors.primary : Colors.white70, size: 20),
        title: Text(title, style: TextStyle(color: isActive ? Colors.white : Colors.white70, fontSize: 14, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
        onTap: onTap,
      ),
    );
  }

  Widget _buildMobileStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(12), 
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 20),
              Expanded(
                child: Text(
                  title, 
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textLight, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value, 
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accent),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileOrderRow(String id, String customer, String price) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(id, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark, fontSize: 13)),
              Text(customer, style: const TextStyle(fontSize: 12, color: AppColors.textDark)),
            ],
          ),
          Row(
            children: [
              Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Colors.grey),
            ],
          )
        ],
      ),
    );
  }
}

class UserHeaderAdmin extends StatelessWidget {
  const UserHeaderAdmin({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 50, bottom: 20, left: 20),
      color: Colors.black12, 
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(backgroundColor: Colors.white, radius: 24, child: Icon(Icons.admin_panel_settings, color: AppColors.accent)),
          SizedBox(height: 12),
          Text('Quản Trị Viên', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          Text('admin@glow.com', style: TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}