// lib/views/user/home_screen.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/models/product.dart';
import 'package:web_skincare_app/services/product_service.dart';
import 'package:web_skincare_app/services/cart_service.dart';
import 'package:web_skincare_app/views/user/product_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFBFBFB),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
              child: const TextField(
                decoration: InputDecoration(
                  icon: Icon(Icons.search, color: Colors.grey),
                  hintText: 'Tìm kiếm mỹ phẩm, serum...',
                  hintStyle: TextStyle(fontSize: 13),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.primary, AppColors.accent]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('RỰC RỠ NGÀY HÈ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 4),
                  Text('Giảm ngay 20% cho các sản phẩm cấp ẩm chuyên sâu', style: TextStyle(color: Color(0xD6FFFFFF), fontSize: 11)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('SẢN PHẨM BÁN CHẠY', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.accent)),
            const SizedBox(height: 12),

            // Lấy sản phẩm thật từ Firestore, tự cập nhật khi Admin thêm/sửa/xóa
            StreamBuilder<List<Product>>(
              stream: ProductService().getProducts(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Lỗi: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final products = snapshot.data!;
                if (products.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: Text('Chưa có sản phẩm nào.')),
                  );
                }
                // Chỉ hiện tối đa 4 sản phẩm ở trang chủ (bán chạy)
                final displayProducts = products.take(4).toList();
                return GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.75,
                  children: displayProducts.map((p) => _buildProductCard(context, p)).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product p) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ProductDetailScreen(product: p)),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Container(
                  width: double.infinity,
                  color: Colors.grey.shade50,
                  child: p.imageUrl.isNotEmpty
                      ? Image.network(p.imageUrl, fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => const Icon(Icons.broken_image_outlined, color: Colors.grey, size: 32))
                      : const Icon(Icons.spa_outlined, color: AppColors.primary, size: 36),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.accent)),
                  const SizedBox(height: 2),
                  Text(p.price, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 11)),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    height: 26,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: () async {
                        await CartService().addToCart(p);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Đã thêm ${p.name} vào giỏ hàng!'), duration: const Duration(milliseconds: 800)),
                        );
                      },
                      child: const Text('Mua ngay', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}