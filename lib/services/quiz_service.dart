// lib/services/quiz_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart'; // Cần thiết để sử dụng hàm debugPrint
import '../models/quiz_result.dart';

class QuizService {
  final _ref = FirebaseFirestore.instance.collection('quiz_results');

  // Lưu kết quả trắc nghiệm lên Firestore
  Future<void> saveResult(int selectedAnswer, String skinType) async {
    try {
      // Lấy UID của user hiện tại đang đăng nhập
      final uid = FirebaseAuth.instance.currentUser!.uid;
      
      final result = QuizResult(
        userId: uid,
        selectedAnswer: selectedAnswer,
        skinType: skinType,
        createdAt: DateTime.now(),
      );
      
      // Thêm dữ liệu mới vào collection 'quiz_results'
      await _ref.add(result.toMap());
    } catch (e) {
      // Không chặn người dùng xem kết quả trên giao diện app dù lưu lịch sử bị lỗi
      debugPrint('Lỗi lưu kết quả quiz: $e');
    }
  }
}