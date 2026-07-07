// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/app_user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CollectionReference _usersRef = FirebaseFirestore.instance.collection('users');

  User? get currentUser => _auth.currentUser;

  // Đăng nhập
  Future<AppUser> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
      final doc = await _usersRef.doc(cred.user!.uid).get();
      
      if (!doc.exists || doc.data() == null) {
        throw Exception('Không tìm thấy thông tin người dùng trên hệ thống.');
      }
      
      final data = doc.data() as Map<String, dynamic>;
      final user = AppUser.fromMap(doc.id, data);

      if (user.isLocked) {
        await _auth.signOut();
        throw Exception('Tài khoản của bạn đã bị khóa. Vui lòng liên hệ quản trị viên.');
      }

      return user;
    } catch (e) {
      debugPrint('==> LỖI ĐĂNG NHẬP: $e');
      rethrow;
    }
  }

  // Đăng ký
  Future<AppUser> register(String name, String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      final role = email.toLowerCase().contains('admin') ? 'admin' : 'user';
      final newUser = AppUser(uid: cred.user!.uid, name: name, email: email, role: role);
      await _usersRef.doc(cred.user!.uid).set(newUser.toMap());
      return newUser;
    } catch (e) {
      debugPrint('==> LỖI ĐĂNG KÝ: $e');
      rethrow;
    }
  }

  // Gửi email đặt lại mật khẩu
  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  // Lấy thông tin user hiện tại đang đăng nhập
  Future<AppUser?> getCurrentUserData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;
      
      final doc = await _usersRef.doc(user.uid).get();
      if (!doc.exists || doc.data() == null) {
        debugPrint('==> AUTH SERVICE: Document của user không tồn tại.');
        return null;
      }
      
      final data = doc.data() as Map<String, dynamic>;
      return AppUser.fromMap(doc.id, data);
    } catch (e) {
      debugPrint('==> LỖI TẠI GET_CURRENT_USER_DATA: $e');
      return null;
    }
  }

  // CẬP NHẬT TÊN HIỂN THỊ CỦA USER (BẮT BUỘC PHẢI NẰM Ở ĐÂY)
  Future<void> updateUserName(String uid, String newName) {
    return _usersRef.doc(uid).update({'name': newName});
  }

  // Lấy danh sách tất cả user
  Stream<List<AppUser>> getAllUsers() {
    return _usersRef.snapshots().map((snap) {
      return snap.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>? ?? {};
        return AppUser.fromMap(doc.id, data);
      }).toList();
    });
  }

  // Khóa / Mở khóa tài khoản người dùng
  Future<void> setUserLocked(String uid, bool isLocked) {
    return _usersRef.doc(uid).update({'isLocked': isLocked});
  }

  // Đăng xuất
  Future<void> logout() => _auth.signOut();
} // Dấu đóng ngoặc kết thúc class AuthService