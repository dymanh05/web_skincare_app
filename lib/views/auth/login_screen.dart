// lib/views/auth/login_screen.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/widgets/user_navbar.dart'; // Đã thay đổi import màn hình UserNavbar
import 'package:web_skincare_app/views/admin/dashboard_screen.dart';
import 'package:web_skincare_app/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoginTab = true; // true: Hiển thị Đăng nhập, false: Hiển thị Đăng ký
  bool _isObscure = true;
  bool _isLoading = false;

  final AuthService _authService = AuthService();

  // Khóa quản lý Form
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();

  // Bộ điều khiển ô nhập liệu
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _registerNameController = TextEditingController();
  final _registerEmailController = TextEditingController();
  final _registerPasswordController = TextEditingController();
  final _registerConfirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _registerNameController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    _registerConfirmPasswordController.dispose();
    super.dispose();
  }

  // --- XỬ LÝ ĐĂNG NHẬP BẰNG FIREBASE AUTH ---
  void _handleLogin() async {
    if (_loginFormKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final user = await _authService.login(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );

        if (!mounted) return;
        setState(() => _isLoading = false);

        if (user.role == 'admin') {
          // Nếu là tài khoản admin -> Điều hướng sang trang quản trị Admin
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const DashboardScreen()),
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Xin chào Admin! Đã đăng nhập vào hệ thống quản trị.'),
              backgroundColor: Colors.indigo,
            ),
          );
        } else {
          // Nếu là tài khoản thường -> Điều hướng sang thanh điều hướng UserNavbar
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const UserNavbar()),
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đăng nhập thành công vào hệ thống GLOW!'),
              backgroundColor: Colors.teal,
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đăng nhập thất bại: ${_friendlyError(e)}')),
        );
      }
    }
  }

  // --- XỬ LÝ ĐĂNG KÝ TÀI KHOẢN BẰNG FIREBASE AUTH ---
  void _handleRegister() async {
    if (_registerFormKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        await _authService.register(
          _registerNameController.text.trim(),
          _registerEmailController.text.trim(),
          _registerPasswordController.text.trim(),
        );

        if (!mounted) return;
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đăng ký tài khoản thành công! Mời bạn đăng nhập.'),
            backgroundColor: Colors.teal,
          ),
        );
        setState(() => _isLoginTab = true); // Tự động chuyển về tab Đăng nhập
      } catch (e) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đăng ký thất bại: ${_friendlyError(e)}')),
        );
      }
    }
  }

  // --- CHUYỂN LỖI FIREBASE THÀNH THÔNG BÁO DỄ HIỂU ---
  String _friendlyError(Object e) {
    final msg = e.toString();
    if (msg.contains('email-already-in-use')) return 'Email này đã được đăng ký.';
    if (msg.contains('weak-password')) return 'Mật khẩu quá yếu, cần ít nhất 6 ký tự.';
    if (msg.contains('user-not-found')) return 'Không tìm thấy tài khoản với email này.';
    if (msg.contains('wrong-password')) return 'Sai mật khẩu, vui lòng thử lại.';
    if (msg.contains('invalid-email')) return 'Định dạng email không hợp lệ.';
    if (msg.contains('invalid-credential')) return 'Email hoặc mật khẩu không đúng.';
    if (msg.contains('network-request-failed')) return 'Lỗi kết nối mạng, vui lòng thử lại.';
    return msg;
  }

  // --- HIỂN THỊ HỘP THOẠI QUÊN MẬT KHẨU ---
  void _showForgotPasswordDialog() {
    final forgotEmailController = TextEditingController();
    final forgotFormKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Quên mật khẩu?', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent)),
        content: Form(
          key: forgotFormKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Nhập Email tài khoản, hệ thống sẽ gửi mã đặt lại mật khẩu.', style: TextStyle(fontSize: 13, color: AppColors.textLight)),
              const SizedBox(height: 16),
              TextFormField(
                controller: forgotEmailController,
                validator: (value) => (value == null || !value.contains('@')) ? 'Email không hợp lệ' : null,
                decoration: InputDecoration(
                  labelText: 'Địa chỉ Email',
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
            onPressed: () async {
              if (forgotFormKey.currentState!.validate()) {
                try {
                  await _authService.sendPasswordResetEmail(forgotEmailController.text.trim());
                  if (!mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Đã gửi yêu cầu đặt lại mật khẩu tới ${forgotEmailController.text}!'), backgroundColor: Colors.teal),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Lỗi: ${_friendlyError(e)}')),
                  );
                }
              }
            },
            child: const Text('Gửi yêu cầu', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 450),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade100),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 20, offset: const Offset(0, 10))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // LOGO CHUNG
                  const Icon(Icons.spa_rounded, size: 44, color: AppColors.primaryDark),
                  const SizedBox(height: 12),
                  const Text('GLOW SKINCARE', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.accent, letterSpacing: 1.5)),
                  const SizedBox(height: 24),

                  // THANH ĐIỀU HƯỚNG TAB ĐĂNG NHẬP / ĐĂNG KÝ
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _isLoginTab = true),
                          child: Column(
                            children: [
                              Text('ĐĂNG NHẬP', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: _isLoginTab ? AppColors.primaryDark : AppColors.textLight)),
                              const SizedBox(height: 8),
                              Container(height: 2, color: _isLoginTab ? AppColors.primaryDark : Colors.transparent),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _isLoginTab = false),
                          child: Column(
                            children: [
                              Text('ĐĂNG KÝ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: !_isLoginTab ? AppColors.primaryDark : AppColors.textLight)),
                              const SizedBox(height: 8),
                              Container(height: 2, color: !_isLoginTab ? AppColors.primaryDark : Colors.transparent),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // NỘI DUNG FORM ĐỘNG THEO TAB
                  _isLoginTab ? _buildLoginForm() : _buildRegisterForm(),

                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: Divider(color: Colors.grey.shade200)),
                      const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('Hoặc tiếp tục với', style: TextStyle(color: AppColors.textLight, fontSize: 11))),
                      Expanded(child: Divider(color: Colors.grey.shade200)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // --- NÚT ĐĂNG NHẬP GOOGLE TĨNH (chưa kết nối, để dành cho bước sau) ---
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Tính năng đăng nhập Google đang được chuẩn bị để kết nối Firebase.')),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.g_mobiledata_rounded, color: Colors.blue.shade700, size: 28),
                          const SizedBox(width: 4),
                          const Text('Đăng nhập bằng Google', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w600, fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // CẤU TRÚC FORM ĐĂNG NHẬP
  Widget _buildLoginForm() {
    return Form(
      key: _loginFormKey,
      child: Column(
        children: [
          TextFormField(
            controller: _emailController,
            validator: (value) => (value == null || !value.contains('@')) ? 'Địa chỉ Email không đúng định dạng' : null,
            decoration: InputDecoration(labelText: 'Địa chỉ Email', prefixIcon: const Icon(Icons.email_outlined, size: 18), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: _isObscure,
            validator: (value) => (value == null || value.length < 6) ? 'Mật khẩu phải từ 6 ký tự' : null,
            decoration: InputDecoration(
              labelText: 'Mật khẩu',
              prefixIcon: const Icon(Icons.lock_outline, size: 18),
              suffixIcon: IconButton(icon: Icon(_isObscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18), onPressed: () => setState(() => _isObscure = !_isObscure)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: _showForgotPasswordDialog, child: const Text('Quên mật khẩu?', style: TextStyle(color: AppColors.primaryDark, fontSize: 12))),
          ),
          const SizedBox(height: 8),
          _buildActionButton('ĐĂNG NHẬP', _handleLogin),
        ],
      ),
    );
  }

  // CẤU TRÚC FORM ĐĂNG KÝ
  Widget _buildRegisterForm() {
    return Form(
      key: _registerFormKey,
      child: Column(
        children: [
          TextFormField(
            controller: _registerNameController,
            validator: (value) => (value == null || value.isEmpty) ? 'Vui lòng nhập Họ và tên' : null,
            decoration: InputDecoration(labelText: 'Họ và tên', prefixIcon: const Icon(Icons.badge_outlined, size: 18), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _registerEmailController,
            validator: (value) => (value == null || !value.contains('@')) ? 'Email không hợp lệ' : null,
            decoration: InputDecoration(labelText: 'Địa chỉ Email', prefixIcon: const Icon(Icons.email_outlined, size: 18), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _registerPasswordController,
            obscureText: true,
            validator: (value) => (value == null || value.length < 6) ? 'Mật khẩu từ 6 ký tự trở lên' : null,
            decoration: InputDecoration(labelText: 'Mật khẩu', prefixIcon: const Icon(Icons.lock_outline, size: 18), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _registerConfirmPasswordController,
            obscureText: true,
            validator: (value) {
              if (value != _registerPasswordController.text) return 'Mật khẩu xác nhận chưa khớp';
              return null;
            },
            decoration: InputDecoration(labelText: 'Xác nhận mật khẩu', prefixIcon: const Icon(Icons.gpp_good_outlined, size: 18), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
          ),
          const SizedBox(height: 20),
          _buildActionButton('ĐĂNG KÝ TÀI KHOẢN', _handleRegister),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, VoidCallback action) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
        onPressed: _isLoading ? null : action,
        child: _isLoading
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
            : Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
      ),
    );
  }
}