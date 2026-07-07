// lib/views/admin/manage_articles_screen.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/models/article.dart';
import 'package:web_skincare_app/services/article_service.dart';
import 'package:web_skincare_app/utils/icon_color_helper.dart';
import 'package:web_skincare_app/views/admin/dashboard_screen.dart';
import 'package:web_skincare_app/views/admin/manage_products_screen.dart';
import 'package:web_skincare_app/views/admin/manage_orders_screen.dart';
import 'package:web_skincare_app/views/admin/manage_users_screen.dart';
import 'package:web_skincare_app/views/admin/manage_spa_services_screen.dart'; // Đã thêm import màn hình quản lý dịch vụ
import 'package:web_skincare_app/views/admin/manage_appointments_screen.dart'; // Đã thêm import màn hình quản lý lịch hẹn
import 'package:web_skincare_app/views/auth/login_screen.dart';

class ManageArticlesScreen extends StatefulWidget {
  const ManageArticlesScreen({super.key});

  @override
  State<ManageArticlesScreen> createState() => _ManageArticlesScreenState();
}

class _ManageArticlesScreenState extends State<ManageArticlesScreen> {
  final ArticleService _articleService = ArticleService();

  void _showArticleFormDialog({Article? existing}) {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: existing?.title ?? '');
    final summaryController = TextEditingController(text: existing?.summary ?? '');
    final readTimeController = TextEditingController(text: existing?.readTime ?? '');
    String selectedIcon = existing?.iconName ?? availableIconNames.first;
    String selectedColor = existing?.colorName ?? availableColorNames.first;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text(
            existing == null ? 'Thêm bài viết mới' : 'Sửa bài viết',
            style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleController,
                    validator: (v) => (v == null || v.isEmpty) ? 'Nhập tiêu đề' : null,
                    decoration: const InputDecoration(labelText: 'Tiêu đề bài viết'),
                  ),
                  TextFormField(
                    controller: summaryController,
                    validator: (v) => (v == null || v.isEmpty) ? 'Nhập tóm tắt' : null,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Tóm tắt nội dung'),
                  ),
                  TextFormField(
                    controller: readTimeController,
                    validator: (v) => (v == null || v.isEmpty) ? 'Nhập thời gian đọc' : null,
                    decoration: const InputDecoration(labelText: 'Thời gian đọc (ví dụ: 5 phút đọc)'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedIcon,
                    decoration: const InputDecoration(labelText: 'Icon'),
                    items: availableIconNames
                        .map((name) => DropdownMenuItem(
                              value: name,
                              child: Row(
                                children: [
                                  Icon(getIconByName(name), size: 18),
                                  const SizedBox(width: 8),
                                  Text(name),
                                ],
                              ),
                            ))
                        .toList(),
                    onChanged: (value) => setDialogState(() => selectedIcon = value!),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedColor,
                    decoration: const InputDecoration(labelText: 'Màu sắc'),
                    items: availableColorNames
                        .map((name) => DropdownMenuItem(
                              value: name,
                              child: Row(
                                children: [
                                  CircleAvatar(backgroundColor: getColorByName(name), radius: 8),
                                  const SizedBox(width: 8),
                                  Text(name),
                                ],
                              ),
                            ))
                        .toList(),
                    onChanged: (value) => setDialogState(() => selectedColor = value!),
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
                  final article = Article(
                    id: existing?.id ?? '',
                    title: titleController.text.trim(),
                    summary: summaryController.text.trim(),
                    readTime: readTimeController.text.trim(),
                    iconName: selectedIcon,
                    colorName: selectedColor,
                  );

                  try {
                    if (existing == null) {
                      await _articleService.addArticle(article);
                    } else {
                      await _articleService.updateArticle(existing.id, article);
                    }
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(existing == null ? 'Đã thêm bài viết!' : 'Đã cập nhật bài viết!')),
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
      ),
    );
  }

  void _confirmDelete(Article article) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa bài "${article.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await _articleService.deleteArticle(article.id);
              if (!context.mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa bài viết.')));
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
        title: const Text('QUẢN LÝ BÀI VIẾT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_box_rounded, color: Colors.white),
            onPressed: () => _showArticleFormDialog(),
          )
        ],
      ),
      drawer: _buildAdminDrawer(context, 'article'),
      body: StreamBuilder<List<Article>>(
        stream: _articleService.getArticles(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final articles = snapshot.data!;
          if (articles.isEmpty) {
            return const Center(child: Text('Chưa có bài viết nào. Bấm + để thêm.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: articles.map((a) => _buildArticleItem(a)).toList(),
          );
        },
      ),
    );
  }

  Widget _buildArticleItem(Article a) {
    final icon = getIconByName(a.iconName);
    final color = getColorByName(a.colorName);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
        title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.accent)),
        subtitle: Text(a.readTime, style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 20),
              onPressed: () => _showArticleFormDialog(existing: a),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
              onPressed: () => _confirmDelete(a),
            ),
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