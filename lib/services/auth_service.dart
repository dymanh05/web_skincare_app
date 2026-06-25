// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CollectionReference _usersRef = FirebaseFirestore.instance.collection('users');

  User? get currentUser => _auth.currentUser;

  // Đăng nhập (có kiểm tra trạng thái khóa tài khoản)
  Future<AppUser> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    final doc = await _usersRef.doc(cred.user!.uid).get();
    
    if (!doc.exists) {
      throw Exception('Không tìm thấy thông tin người dùng.');
    }
    
    final user = AppUser.fromMap(doc.id, doc.data() as Map<String, dynamic>);

    // Nếu tài khoản bị Admin khóa, đăng xuất ngay và báo lỗi
    if (user.isLocked) {
      await _auth.signOut(); // đăng xuất ngay vì bị khóa
      throw Exception('Tài khoản của bạn đã bị khóa. Vui lòng liên hệ quản trị viên.');
    }

    return user;
  }

  // Đăng ký
  Future<AppUser> register(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);

    // Quy ước: email chứa "admin" sẽ được gán role admin, còn lại là user
    final role = email.toLowerCase().contains('admin') ? 'admin' : 'user';

    final newUser = AppUser(uid: cred.user!.uid, name: name, email: email, role: role);
    await _usersRef.doc(cred.user!.uid).set(newUser.toMap());
    return newUser;
  }

  // Gửi email đặt lại mật khẩu
  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  // Lấy thông tin user hiện tại đang đăng nhập
  Future<AppUser?> getCurrentUserData() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _usersRef.doc(user.uid).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  // Lấy danh sách tất cả user (Dành cho chức năng quản lý của Admin)
  Stream<List<AppUser>> getAllUsers() {
    return _usersRef.snapshots().map((snap) => snap.docs
        .map((doc) => AppUser.fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .toList());
  }

  // Khóa / Mở khóa tài khoản người dùng
  Future<void> setUserLocked(String uid, bool isLocked) {
    return _usersRef.doc(uid).update({'isLocked': isLocked});
  }

  // Đăng xuất
  Future<void> logout() => _auth.signOut();
}