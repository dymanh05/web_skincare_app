// lib/utils/icon_color_helper.dart
import 'package:flutter/material.dart';

IconData getIconByName(String name) {
  switch (name) {
    case 'wb_sunny': return Icons.wb_sunny_outlined;
    case 'spa': return Icons.spa_outlined;
    case 'gpp_bad': return Icons.gpp_bad_outlined;
    case 'water_drop': return Icons.water_drop_outlined;
    case 'face': return Icons.face_retouching_natural_outlined;
    case 'science': return Icons.science_outlined;
    default: return Icons.article_outlined;
  }
}

Color getColorByName(String name) {
  switch (name) {
    case 'orange': return Colors.orange;
    case 'teal': return Colors.teal;
    case 'redAccent': return Colors.redAccent;
    case 'blue': return Colors.blue;
    case 'purple': return Colors.purple;
    case 'green': return Colors.green;
    default: return Colors.teal;
  }
}

// Danh sách lựa chọn cho Dropdown khi Admin thêm bài viết
const List<String> availableIconNames = ['wb_sunny', 'spa', 'gpp_bad', 'water_drop', 'face', 'science'];
const List<String> availableColorNames = ['orange', 'teal', 'redAccent', 'blue', 'purple', 'green'];