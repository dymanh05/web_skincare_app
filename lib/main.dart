// lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/views/auth/login_screen.dart';
import 'package:web_skincare_app/widgets/user_navbar.dart';
import 'package:web_skincare_app/views/admin/dashboard_screen.dart';
import 'package:web_skincare_app/services/auth_service.dart';
import 'package:web_skincare_app/models/app_user.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Glow Skincare Admin & User',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (!authSnapshot.hasData) {
          return const LoginScreen();
        }

        // Tích hợp xử lý timeout để ngăn chặn lỗi treo Loading vô tận khi mạng kém
        return FutureBuilder<AppUser?>(
          future: AuthService().getCurrentUserData().timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              debugPrint('==> LỖI: Lấy thông tin user bị Timeout sau 10 giây!');
              return null; // Trả về null để điều hướng sang LoginScreen thay vì treo máy
            },
          ),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }

            final user = userSnapshot.data;
            if (user == null) {
              return const LoginScreen();
            }

            return user.role == 'admin' ? const DashboardScreen() : const UserNavbar();
          },
        );
      },
    );
  }
}