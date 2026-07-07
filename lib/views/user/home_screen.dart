// lib/views/user/home_screen.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/models/product.dart';
import 'package:web_skincare_app/services/product_service.dart';
import 'package:web_skincare_app/services/cart_service.dart';
import 'package:web_skincare_app/views/user/product_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onGoToProducts;
  final VoidCallback? onGoToAppointment;

  const HomeScreen({
    super.key,
    this.onGoToProducts,
    this.onGoToAppointment,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFBFBFB),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HERO BANNER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.accent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Chào mừng đến với', style: TextStyle(color: Color(0xD6FFFFFF), fontSize: 13)),
                  const Text('GLOW SKINCARE ✨', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  const SizedBox(height: 4),
                  const Text('Giảm ngay 20% cho sản phẩm cấp ẩm chuyên sâu', style: TextStyle(color: Color(0xD6FFFFFF), fontSize: 12)),
                  const SizedBox(height: 16),
                  // Thanh tìm kiếm
                  GestureDetector(
                    onTap: onGoToProducts,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                      child: const Row(
                        children: [
                          Icon(Icons.search, color: Colors.grey, size: 20),
                          SizedBox(width: 10),
                          Text('Tìm kiếm mỹ phẩm, serum...', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // DANH MỤC NỔI BẬT
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('DANH MỤC', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.accent)),
                  GestureDetector(
                    onTap: onGoToProducts,
                    child: const Text('Xem tất cả ›', style: TextStyle(fontSize: 12, color: AppColors.primary)),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 90,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildCategoryItem(Icons.water_drop_outlined, 'Serum', Colors.teal, onGoToProducts),
                  _buildCategoryItem(Icons.bubble_chart_outlined, 'Sữa rửa mặt', Colors.blue, onGoToProducts),
                  _buildCategoryItem(Icons.local_florist_outlined, 'Toner', Colors.purple, onGoToProducts),
                  _buildCategoryItem(Icons.wb_sunny_outlined, 'Kem chống nắng', Colors.orange, onGoToProducts),
                ],
              ),
            ),

            // SẢN PHẨM BÁN CHẠY
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('SẢN PHẨM BÁN CHẠY 🔥', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.accent)),
                  GestureDetector(
                    onTap: onGoToProducts,
                    child: const Text('Xem tất cả ›', style: TextStyle(fontSize: 12, color: AppColors.primary)),
                  ),
                ],
              ),
            ),

            StreamBuilder<List<Product>>(
              stream: ProductService().getProducts(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final products = snapshot.data!.take(4).toList();
                if (products.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: Text('Chưa có sản phẩm nào.')),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.75,
                    children: products.map((p) => _buildProductCard(context, p)).toList(),
                  ),
                );
              },
            ),

            // BANNER DỊCH VỤ SPA
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryDark.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.spa_rounded, color: AppColors.accent, size: 36),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Chăm sóc da tại spa', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.accent)),
                          SizedBox(height: 4),
                          Text('Đặt lịch hẹn ngay hôm nay\nNhận ưu đãi đặc biệt!', style: TextStyle(fontSize: 11, color: AppColors.textLight, height: 1.4)),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: onGoToAppointment, // ← gọi callback chuyển tab
                      child: const Text('Đặt lịch', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItem(IconData icon, String label, Color color, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap, // ← bấm vào chuyển sang tab Sản phẩm
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        width: 76,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withOpacity(0.2)),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500), textAlign: TextAlign.center, maxLines: 2),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product p) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetailScreen(product: p))),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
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