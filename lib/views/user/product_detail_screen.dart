// lib/views/user/product_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/models/product.dart';
import 'package:web_skincare_app/services/cart_service.dart';
import 'package:web_skincare_app/services/product_service.dart'; // Đã thêm import ProductService

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final CartService _cartService = CartService();
  final ProductService _productService = ProductService(); // Khởi tạo đối tượng ProductService
  bool _isAdding = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.accent, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('CHI TIẾT SẢN PHẨM', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 15)),
        centerTitle: true,
        actions: [
          // Thêm nút thả tim yêu thích vào thanh AppBar lắng nghe dữ liệu thời gian thực
          StreamBuilder<List<String>>(
            stream: _productService.getFavoriteIds(),
            builder: (context, snapshot) {
              final isFav = snapshot.data?.contains(widget.product.id) ?? false;
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: isFav ? Colors.redAccent : Colors.grey,
                ),
                onPressed: () => _productService.toggleFavorite(widget.product.id),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: double.infinity,
                      height: 260,
                      color: Colors.grey.shade50,
                      child: p.imageUrl.isNotEmpty
                          ? Image.network(
                              p.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) =>
                                  const Icon(Icons.broken_image_outlined, color: Colors.grey, size: 60),
                            )
                          : const Icon(Icons.spa_outlined, color: AppColors.primary, size: 80),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(p.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.accent)),
                  const SizedBox(height: 8),
                  Text(p.price, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.redAccent)),

                  const Divider(height: 32),

                  const Text('Thông tin sản phẩm', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.accent)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.public_outlined, size: 16, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text('Xuất xứ: ${p.origin}', style: const TextStyle(fontSize: 13, color: AppColors.textDark)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.category_outlined, size: 16, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text('Danh mục: ${p.category}', style: const TextStyle(fontSize: 13, color: AppColors.textDark)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    children: [
                      Icon(Icons.gpp_good_outlined, color: Colors.teal, size: 18),
                      SizedBox(width: 6),
                      Text('Cam kết chính hãng 100%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.teal)),
                    ],
                  )
                ],
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, -5))],
              border: Border(top: BorderSide(color: Colors.grey.shade100)),
            ),
            child: Row(
              children: [
                Container(
                  height: 46,
                  width: 50,
                  decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.accent, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: _isAdding
                          ? null
                          : () async {
                              setState(() => _isAdding = true);
                              try {
                                await _cartService.addToCart(p);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Đã thêm ${p.name} vào giỏ hàng!')),
                                );
                              } catch (e) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Lỗi: $e')),
                                );
                              } finally {
                                if (context.mounted) setState(() => _isAdding = false);
                              }
                            },
                      child: _isAdding
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('THÊM VÀO GIỎ HÀNG', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}