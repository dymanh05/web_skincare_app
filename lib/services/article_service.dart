// lib/services/article_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/article.dart';

class ArticleService {
  final _ref = FirebaseFirestore.instance.collection('articles');

  Stream<List<Article>> getArticles() {
    return _ref.snapshots().map((snap) =>
        snap.docs.map((doc) => Article.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList());
  }

  Future<void> addArticle(Article a) => _ref.add(a.toMap());
  Future<void> updateArticle(String id, Article a) => _ref.doc(id).update(a.toMap());
  Future<void> deleteArticle(String id) => _ref.doc(id).delete();
}