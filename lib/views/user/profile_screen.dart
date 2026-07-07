// lib/views/user/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/views/auth/login_screen.dart';
import 'package:web_skincare_app/views/user/order_history_screen.dart';
import 'package:web_skincare_app/views/user/skin_knowledge_screen.dart';
import 'package:web_skincare_app/views/user/skin_quiz_screen.dart';
import 'package:web_skincare_app/views/user/my_appointments_screen.dart';
import 'package:web_skincare_app/views/user/edit_profile_screen.dart';
import 'package:web_skincare_app/views/user/address_screen.dart';
import 'package:web_skincare_app/views/user/favorites_screen.dart';
import 'package:web_skincare_app/views/user/payment_screen.dart';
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
                InkWell(
                  onTap: user == null
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => EditProfileScreen(user: user)),
                          ).then((_) => setState(() {}));
                        },
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.primary,
                        child: Icon(Icons.person, size: 44, color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(displayName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accent)),
                          const SizedBox(width: 4),
                          const Icon(Icons.edit_outlined, size: 14, color: AppColors.accent),
                        ],
                      ),
                      Text(displayEmail, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                _buildProfileMenu(Icons.receipt_long_outlined, 'Lịch sử đơn hàng', onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const OrderHistoryScreen()));
                }),
                _buildProfileMenu(Icons.event_note_outlined, 'Lịch hẹn của tôi', onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const MyAppointmentsScreen()));
                }),
                _buildProfileMenu(Icons.menu_book_outlined, 'Kiến thức da liễu', onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => Scaffold(
                    appBar: AppBar(
                      backgroundColor: Colors.white,
                      elevation: 0.5,
                      leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.accent, size: 20), onPressed: () => Navigator.pop(context)),
                      title: const Text('KIẾN THỨC DA LIỄU', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 15)),
                      centerTitle: true,
                    ),
                    body: const SkinKnowledgeScreen(),
                  )));
                }),
                _buildProfileMenu(Icons.quiz_outlined, 'Trắc nghiệm da', onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => Scaffold(
                    appBar: AppBar(
                      backgroundColor: Colors.white,
                      elevation: 0.5,
                      leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.accent, size: 20), onPressed: () => Navigator.pop(context)),
                      title: const Text('TRẮC NGHIỆM DA', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 15)),
                      centerTitle: true,
                    ),
                    body: const SkinQuizScreen(),
                  )));
                }),
                _buildProfileMenu(Icons.bookmark_border_rounded, 'Sản phẩm đã yêu thích', onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const FavoritesScreen()));
                }),
                _buildProfileMenu(Icons.location_on_outlined, 'Sổ địa chỉ nhận hàng', onTap: () {
                  // Đã bỏ từ khóa const ở đây để fix lỗi biên dịch
                  Navigator.push(context, MaterialPageRoute(builder: (context) => AddressScreen()));
                }),
                _buildProfileMenu(Icons.payment_outlined, 'Phương thức thanh toán', onTap: () {
                  // Đã bỏ từ khóa const ở đây để fix lỗi biên dịch
                  Navigator.push(context, MaterialPageRoute(builder: (context) => PaymentScreen()));
                }),
                _buildProfileMenu(Icons.shield_outlined, 'Bảo mật tài khoản', onTap: () {
                  _showChangePasswordDialog(context);
                }),
                _buildProfileMenu(Icons.help_outline_rounded, 'Trung tâm trợ giúp', onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      title: const Text('Trung tâm trợ giúp', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent)),
                      content: const Text(
                        'Mọi thắc mắc về sản phẩm, đơn hàng, hoặc lịch hẹn, vui lòng liên hệ:\n\n'
                        '📞 Hotline: 1900 0000\n'
                        '📧 Email: support@glowskincare.vn\n'
                        '🕐 Giờ làm việc: 8:00 - 21:00 hàng ngày',
                        style: TextStyle(fontSize: 13, height: 1.5),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng', style: TextStyle(color: AppColors.primary))),
                      ],
                    ),
                  );
                }),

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

  void _showChangePasswordDialog(BuildContext context) {
    final emailController = TextEditingController(text: FirebaseAuth.instance.currentUser?.email ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Đổi mật khẩu', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hệ thống sẽ gửi email đặt lại mật khẩu tới địa chỉ email của bạn.',
              style: TextStyle(fontSize: 13, color: AppColors.textLight),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: emailController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Email tài khoản',
                prefixIcon: const Icon(Icons.email_outlined, size: 18),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
            onPressed: () async {
              try {
                await _authService.sendPasswordResetEmail(emailController.text);
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Đã gửi email đặt lại mật khẩu tới ${emailController.text}!'), backgroundColor: Colors.teal),
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
              }
            },
            child: const Text('Gửi yêu cầu', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}