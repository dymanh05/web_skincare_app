// lib/views/user/favorites_screen.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/models/product.dart';
import 'package:web_skincare_app/services/product_service.dart';
import 'package:web_skincare_app/views/user/product_detail_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final productService = ProductService();

    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.accent, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('SẢN PHẨM YÊU THÍCH', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 15)),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(uid).collection('favorites').snapshots(),
        builder: (context, favSnap) {
          if (!favSnap.hasData) return const Center(child: CircularProgressIndicator());
          final favIds = favSnap.data!.docs.map((d) => d.id).toList();
          if (favIds.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_border_rounded, size: 50, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('Bạn chưa có sản phẩm yêu thích nào.', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }
          return StreamBuilder<List<Product>>(
            stream: productService.getProducts(),
            builder: (context, prodSnap) {
              if (!prodSnap.hasData) return const Center(child: CircularProgressIndicator());
              final favProducts = prodSnap.data!.where((p) => favIds.contains(p.id)).toList();
              if (favProducts.isEmpty) {
                return const Center(child: Text('Không tìm thấy sản phẩm yêu thích.', style: TextStyle(color: Colors.grey)));
              }
              return GridView.count(
                crossAxisCount: 2,
                padding: const EdgeInsets.all(16),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.75,
                children: favProducts.map((p) => InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetailScreen(product: p))),
                  child: Container(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade100)),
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
                                      errorBuilder: (c, e, s) => const Icon(Icons.broken_image_outlined, color: Colors.grey))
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
                              Text(p.price, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 11)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )).toList(),
              );
            },
          );
        },
      ),
    );
  }
}