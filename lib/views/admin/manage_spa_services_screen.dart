// lib/views/admin/manage_spa_services_screen.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/models/spa_service.dart';
import 'package:web_skincare_app/services/spa_service_service.dart';
import 'package:web_skincare_app/views/admin/dashboard_screen.dart';
import 'package:web_skincare_app/views/admin/manage_products_screen.dart';
import 'package:web_skincare_app/views/admin/manage_orders_screen.dart';
import 'package:web_skincare_app/views/admin/manage_users_screen.dart';
import 'package:web_skincare_app/views/admin/manage_articles_screen.dart';
import 'package:web_skincare_app/views/admin/manage_appointments_screen.dart';
import 'package:web_skincare_app/views/auth/login_screen.dart';

class ManageSpaServicesScreen extends StatefulWidget {
  const ManageSpaServicesScreen({super.key});

  @override
  State<ManageSpaServicesScreen> createState() => _ManageSpaServicesScreenState();
}

class _ManageSpaServicesScreenState extends State<ManageSpaServicesScreen> {
  final SpaServiceService _spaServiceService = SpaServiceService();

  void _showFormDialog({SpaService? existing}) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: existing?.name ?? '');
    final descController = TextEditingController(text: existing?.description ?? '');
    final priceController = TextEditingController(text: existing?.price ?? '');
    final durationController = TextEditingController(text: existing?.durationMinutes.toString() ?? '30');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          existing == null ? 'Thêm dịch vụ mới' : 'Sửa dịch vụ',
          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent),
        ),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  validator: (v) => (v == null || v.isEmpty) ? 'Nhập tên dịch vụ' : null,
                  decoration: const InputDecoration(labelText: 'Tên dịch vụ'),
                ),
                TextFormField(
                  controller: descController,
                  maxLines: 3,
                  validator: (v) => (v == null || v.isEmpty) ? 'Nhập mô tả' : null,
                  decoration: const InputDecoration(labelText: 'Mô tả'),
                ),
                TextFormField(
                  controller: priceController,
                  validator: (v) => (v == null || v.isEmpty) ? 'Nhập giá' : null,
                  decoration: const InputDecoration(labelText: 'Giá (ví dụ: 150.000đ)'),
                ),
                TextFormField(
                  controller: durationController,
                  keyboardType: TextInputType.number,
                  validator: (v) => (v == null || v.isEmpty) ? 'Nhập thời gian' : null,
                  decoration: const InputDecoration(labelText: 'Thời gian (phút)'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final service = SpaService(
                  id: existing?.id ?? '',
                  name: nameController.text.trim(),
                  description: descController.text.trim(),
                  price: priceController.text.trim(),
                  durationMinutes: int.tryParse(durationController.text.trim()) ?? 30,
                );

                try {
                  if (existing == null) {
                    await _spaServiceService.addService(service);
                  } else {
                    await _spaServiceService.updateService(existing.id, service);
                  }
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(existing == null ? 'Đã thêm dịch vụ!' : 'Đã cập nhật dịch vụ!')),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
                }
              }
            },
            child: const Text('Lưu', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(SpaService service) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa "${service.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await _spaServiceService.deleteService(service.id);
              if (!context.mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa dịch vụ.')));
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: AppColors.accent,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('QUẢN LÝ DỊCH VỤ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.add_box_rounded, color: Colors.white), onPressed: () => _showFormDialog()),
        ],
      ),
      drawer: _buildAdminDrawer(context, 'spa_service'),
      body: StreamBuilder<List<SpaService>>(
        stream: _spaServiceService.getServices(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final services = snapshot.data!;
          if (services.isEmpty) {
            return const Center(child: Text('Chưa có dịch vụ nào. Bấm + để thêm.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: services.map((s) => _buildServiceItem(s)).toList(),
          );
        },
      ),
    );
  }

  Widget _buildServiceItem(SpaService s) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: const CircleAvatar(backgroundColor: AppColors.primary, child: Icon(Icons.spa_outlined, color: Colors.white)),
        title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.accent)),
        subtitle: Text('${s.price} • ${s.durationMinutes} phút\n${s.description}', style: const TextStyle(fontSize: 11)),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 20), onPressed: () => _showFormDialog(existing: s)),
            IconButton(icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20), onPressed: () => _confirmDelete(s)),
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
          }),
          _buildDrawerTile(context, Icons.event_available_outlined, 'Quản lý lịch hẹn', currentMenu == 'appointment', () {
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