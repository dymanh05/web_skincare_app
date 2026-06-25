// lib/models/app_user.dart
class AppUser {
  final String uid;
  final String name;
  final String email;
  final String role; // 'admin' hoặc 'user'
  final bool isLocked; // Trạng thái khóa tài khoản (true: bị khóa, false: hoạt động)

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.isLocked = false, // Mặc định tài khoản mới tạo sẽ không bị khóa
  });

  // Chuyển đổi dữ liệu từ Firestore (Map) thành đối tượng AppUser trong Dart
  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'user',
      isLocked: data['isLocked'] ?? false,
    );
  }

  // Chuyển đổi đối tượng AppUser thành dữ liệu dạng Map để đẩy lên Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'isLocked': isLocked,
      'createdAt': DateTime.now().toIso8601String(),
    };
  }
}