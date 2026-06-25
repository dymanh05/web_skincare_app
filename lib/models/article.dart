// lib/models/article.dart
class Article {
  final String id;
  final String title;
  final String summary;
  final String readTime;
  final String iconName; // tên icon dạng chữ, ví dụ: 'wb_sunny', 'spa', 'gpp_bad'
  final String colorName; // tên màu dạng chữ, ví dụ: 'orange', 'teal', 'redAccent'

  Article({
    required this.id,
    required this.title,
    required this.summary,
    required this.readTime,
    required this.iconName,
    required this.colorName,
  });

  factory Article.fromMap(String id, Map<String, dynamic> data) {
    return Article(
      id: id,
      title: data['title'] ?? '',
      summary: data['summary'] ?? '',
      readTime: data['readTime'] ?? '',
      iconName: data['iconName'] ?? 'spa',
      colorName: data['colorName'] ?? 'teal',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'summary': summary,
      'readTime': readTime,
      'iconName': iconName,
      'colorName': colorName,
    };
  }
}