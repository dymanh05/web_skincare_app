// lib/constants/colors.dart
import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFFFBEAEB);      // Hồng phấn nền nã
  static const Color primaryDark = Color(0xFFD4A5A5);  // Hồng đất quý phái
  static const Color accent = Color(0xFF2F3E46);       // Xanh đá đậm (Thay cho đen tuyền để tăng sự cao cấp)
  static const Color background = Color(0xFFFDFBF7);   // Trắng kem ivory ngọt ngào
  static const Color surface = Colors.white;
  static const Color textDark = Color(0xFF212529);
  static const Color textLight = Color(0xFF6C757D);
}

class MockAuth {
  // Tài khoản dùng để đăng nhập chạy thử
  static const String adminEmail = "admin@glow.com";
  static const String adminPass = "admin123";
  
  static const String userEmail = "user@glow.com";
  static const String userPass = "user123";
}