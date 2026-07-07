// lib/views/admin/manage_products_screen.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/views/admin/dashboard_screen.dart';
import 'package:web_skincare_app/views/admin/manage_orders_screen.dart';
import 'package:web_skincare_app/views/admin/manage_users_screen.dart';
import 'package:web_skincare_app/views/admin/manage_articles_screen.dart'; 
import 'package:web_skincare_app/views/admin/manage_spa_services_screen.dart'; // Đã thêm import màn hình quản lý dịch vụ
import 'package:web_skincare_app/views/admin/manage_appointments_screen.dart'; // Đã thêm import màn hình quản lý lịch hẹn
import 'package:web_skincare_app/views/auth/login_screen.dart';
import 'package:web_skincare_app/models/product.dart';
import 'package:web_skincare_app/services/product_service.dart';

class ManageProductsScreen extends StatefulWidget {
  const ManageProductsScreen({super.key});

  @override
  State<ManageProductsScreen> createState() => _ManageProductsScreenState();
}

class _ManageProductsScreenState extends State<ManageProductsScreen> {
  final ProductService _productService = ProductService();

  // Danh sách các danh mục cố định chuẩn hóa hệ thống
  final List<String> _categories = const ['Serum', 'Sữa rửa mặt', 'Toner', 'Kem chống nắng'];

  // --- HỘP THOẠI THÊM / SỬA SẢN PHẨM ---
  void _showProductFormDialog({Product? existing}) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: existing?.name ?? '');
    final priceController = TextEditingController(text: existing?.price ?? '');
    final originController = TextEditingController(text: existing?.origin ?? '');
    final categoryController = TextEditingController(text: existing?.category ?? '');
    final imageUrlController = TextEditingController(text: existing?.imageUrl ?? '');

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder( // Thêm StatefulBuilder để Dropdown cập nhật giao diện chính xác trong Dialog
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: Text(
              existing == null ? 'Thêm sản phẩm mới' : 'Sửa sản phẩm',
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
                      validator: (v) => (v == null || v.isEmpty) ? 'Nhập tên sản phẩm' : null,
                      decoration: const InputDecoration(labelText: 'Tên sản phẩm'),
                    ),
                    TextFormField(
                      controller: priceController,
                      validator: (v) => (v == null || v.isEmpty) ? 'Nhập giá' : null,
                      decoration: const InputDecoration(labelText: 'Giá (ví dụ: 350.000đ)'),
                    ),
                    TextFormField(
                      controller: originController,
                      validator: (v) => (v == null || v.isEmpty) ? 'Nhập xuất xứ' : null,
                      decoration: const InputDecoration(labelText: 'Xuất xứ'),
                    ),
                    
                    const SizedBox(height: 12),
                    // Thay đổi từ TextFormField sang DropdownButtonFormField chuẩn hóa dữ liệu đầu vào
                    DropdownButtonFormField<String>(
                      value: _categories.contains(categoryController.text) ? categoryController.text : null,
                      decoration: const InputDecoration(labelText: 'Danh mục'),
                      validator: (v) => (v == null || v.isEmpty) ? 'Chọn danh mục' : null,
                      items: _categories
                          .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                          .toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          categoryController.text = value ?? '';
                        });
                      },
                    ),
                    
                    TextFormField(
                      controller: imageUrlController,
                      decoration: const InputDecoration(labelText: 'Link ảnh (URL)'),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    final product = Product(
                      id: existing?.id ?? '',
                      name: nameController.text.trim(),
                      price: priceController.text.trim(),
                      origin: originController.text.trim(),
                      category: categoryController.text.trim(),
                      imageUrl: imageUrlController.text.trim(),
                    );

                    try {
                      if (existing == null) {
                        await _productService.addProduct(product);
                      } else {
                        await _productService.updateProduct(existing.id, product);
                      }
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(existing == null ? 'Đã thêm sản phẩm!' : 'Đã cập nhật sản phẩm!')),
                      );
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Lỗi: $e')),
                      );
                    }
                  }
                },
                child: const Text('Lưu', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  // --- XÁC NHẬN XÓA ---
  void _confirmDelete(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa "${product.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await _productService.deleteProduct(product.id);
              if (!context.mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Đã xóa sản phẩm.')),
              );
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
        title: const Text('QUẢN LÝ SẢN PHẨM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_box_rounded, color: Colors.white),
            onPressed: () => _showProductFormDialog(),
          )
        ],
      ),
      drawer: _buildAdminDrawer(context, 'product'),
      body: StreamBuilder<List<Product>>(
        stream: _productService.getProducts(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final products = snapshot.data!;
          if (products.isEmpty) {
            return const Center(child: Text('Chưa có sản phẩm nào. Bấm + để thêm.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: products.map((p) => _buildProductItem(p)).toList(),
          );
        },
      ),
    );
  }

  Widget _buildProductItem(Product p) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 60,
                height: 60,
                color: Colors.grey.shade100,
                child: p.imageUrl.isNotEmpty
                    ? Image.network(p.imageUrl, fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => const Icon(Icons.image, color: Colors.grey))
                    : const Icon(Icons.image, color: Colors.grey),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.accent)),
                  const SizedBox(height: 4),
                  Text(p.price, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 13)),
                  Text('Xuất xứ: ${p.origin} • ${p.category}', style: const TextStyle(color: AppColors.textLight, fontSize: 11)),
                ],
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 20),
                  onPressed: () => _showProductFormDialog(existing: p),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
                  onPressed: () => _confirmDelete(p),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

// Hàm bổ trợ dựng Drawer dùng chung toàn cục hệ thống Admin
Widget _buildAdminDrawer(BuildContext context, String currentMenu) {
  return Drawer(
    backgroundColor: AppColors.accent,
    child: Column(
      children: [
        const UserHeaderAdmin(),
        const SizedBox(height: 12),
        _buildDrawerItem(context, Icons.dashboard_outlined, 'Tổng quan doanh thu', currentMenu == 'dashboard', () {
          Navigator.pop(context);
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const DashboardScreen()));
        }),
        _buildDrawerItem(context, Icons.inventory_2_outlined, 'Quản lý sản phẩm', currentMenu == 'product', () {
          Navigator.pop(context);
          if (currentMenu != 'product') {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageProductsScreen()));
          }
        }),
        _buildDrawerItem(context, Icons.shopping_bag_outlined, 'Quản lý đơn hàng', currentMenu == 'order', () {
          Navigator.pop(context);
          if (currentMenu != 'order') {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageOrdersScreen()));
          }
        }),
        _buildDrawerItem(context, Icons.people_alt_outlined, 'Quản lý người dùng', currentMenu == 'user', () {
          Navigator.pop(context);
          if (currentMenu != 'user') {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageUsersScreen()));
          }
        }),
        _buildDrawerItem(context, Icons.article_outlined, 'Quản lý bài viết', currentMenu == 'article', () {
          Navigator.pop(context);
          if (currentMenu != 'article') {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageArticlesScreen()));
          }
        }),
        _buildDrawerItem(context, Icons.design_services_outlined, 'Quản lý dịch vụ', currentMenu == 'service', () {
          Navigator.pop(context);
          if (currentMenu != 'service') {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageSpaServicesScreen()));
          }
        }),
        _buildDrawerItem(context, Icons.calendar_month_outlined, 'Quản lý lịch hẹn', currentMenu == 'appointment', () {
          Navigator.pop(context);
          if (currentMenu != 'appointment') {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ManageAppointmentsScreen()));
          }
        }),
        const Spacer(),
        _buildDrawerItem(context, Icons.logout_rounded, 'Đăng xuất', false, () {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
        }),
        const SizedBox(height: 20),
      ],
    ),
  );
}

Widget _buildDrawerItem(BuildContext context, IconData icon, String title, bool isActive, VoidCallback onTap) {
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