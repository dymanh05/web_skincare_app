// lib/views/user/skin_knowledge_screen.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/models/article.dart';
import 'package:web_skincare_app/services/article_service.dart';
import 'package:web_skincare_app/utils/icon_color_helper.dart';

class SkinKnowledgeScreen extends StatelessWidget {
  const SkinKnowledgeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFBFBFB),
      child: StreamBuilder<List<Article>>(
        stream: ArticleService().getArticles(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final articles = snapshot.data!;
          if (articles.isEmpty) {
            return const Center(child: Text('Chưa có bài viết nào.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: articles.map((a) => _buildKnowledgeCard(a)).toList(),
          );
        },
      ),
    );
  }

  Widget _buildKnowledgeCard(Article a) {
    final icon = getIconByName(a.iconName);
    final color = getColorByName(a.colorName);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade100)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withOpacity(0.1),
                  radius: 18,
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    a.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.accent),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Text(
              a.summary,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700, height: 1.4),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.access_time, size: 12, color: Colors.grey),
                const SizedBox(width: 4),
                Text(a.readTime, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            )
          ],
        ),
      ),
    );
  }
}