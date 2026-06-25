// lib/models/quiz_result.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class QuizResult {
  final String userId;
  final int selectedAnswer;
  final String skinType;
  final DateTime createdAt;

  QuizResult({
    required this.userId,
    required this.selectedAnswer,
    required this.skinType,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'selectedAnswer': selectedAnswer,
      'skinType': skinType,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}