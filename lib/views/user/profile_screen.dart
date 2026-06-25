// lib/views/user/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/views/auth/login_screen.dart';
import 'package:web_skincare_app/views/user/order_history_screen.dart';
import 'package:web_skincare_app/views/user/my_appointments_screen.dart'; // Đã thêm import màn hình xem lịch hẹn
import 'package:web_skincare_app/services/auth_service.dart';
import 'package:web_skincare_app/models/app_user.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      body: FutureBuilder<AppUser?>(
        future: _authService.getCurrentUserData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = snapshot.data;
          final displayName = user?.name ?? 'Khách hàng';
          final displayEmail = user?.email ?? '';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(height: 12),
                const Center(
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.person, size: 44, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 12),
                Text(displayName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accent)),
                Text(displayEmail, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 24),

                _buildProfileMenu(
                  Icons.receipt_long_outlined,
                  'Lịch sử đơn hàng',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const OrderHistoryScreen()),
                    );
                  },
                ),
                // Đã chèn thêm mục Lịch hẹn của tôi vào đây
                _buildProfileMenu(
                  Icons.calendar_month_rounded,
                  'Lịch hẹn của tôi',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const MyAppointmentsScreen()),
                    );
                  },
                ),
                _buildProfileMenu(Icons.bookmark_border_rounded, 'Sản phẩm đã yêu thích'),
                _buildProfileMenu(Icons.location_on_outlined, 'Sổ địa chỉ nhận hàng'),
                _buildProfileMenu(Icons.payment_outlined, 'Phương thức thanh toán'),
                _buildProfileMenu(Icons.shield_outlined, 'Bảo mật tài khoản'),
                _buildProfileMenu(Icons.help_outline_rounded, 'Trung tâm trợ giúp'),

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 18),
                    label: const Text('ĐĂNG XUẤT TÀI KHOẢN', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                    onPressed: () async {
                      await _authService.logout();
                      if (!context.mounted) return;
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileMenu(IconData icon, String title, {VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.accent, size: 20),
        title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
        onTap: onTap ?? () {},
      ),
    );
  }
}