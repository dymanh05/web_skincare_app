// lib/widgets/user_navbar.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/views/user/home_screen.dart';
import 'package:web_skincare_app/views/user/products_list_screen.dart';
import 'package:web_skincare_app/views/user/skin_knowledge_screen.dart';
import 'package:web_skincare_app/views/user/skin_quiz_screen.dart';
import 'package:web_skincare_app/views/user/book_appointment_screen.dart'; // Đã thêm import màn hình đặt lịch
import 'package:web_skincare_app/views/user/cart_screen.dart';
import 'package:web_skincare_app/views/user/profile_screen.dart';

class UserNavbar extends StatefulWidget {
  final int initialIndex;
  const UserNavbar({super.key, this.initialIndex = 0});

  @override
  State<UserNavbar> createState() => _UserNavbarState();
}

class _UserNavbarState extends State<UserNavbar> {
  late int _selectedIndex;

  // Danh sách các màn hình chính tương ứng với thanh Menu dưới đáy (Đã thêm Đặt lịch vào vị trí số 5)
  final List<Widget> _screens = [
    const HomeScreen(),
    const ProductsListScreen(),
    const SkinKnowledgeScreen(),
    const SkinQuizScreen(),
    const BookAppointmentScreen(), // Thêm vào đây
    const CartScreen(),
    const ProfileScreen(),
  ];

  // Danh sách tiêu đề hiển thị trên AppBar ứng với từng màn hình (Đã thêm tiêu đề Đặt lịch)
  final List<String> _titles = [
    'GLOW SKINCARE',
    'DANH SÁCH SẢN PHẨM',
    'KIẾN THỨC DA LIỄU',
    'TRẮC NGHIỆM DA',
    'ĐẶT LỊCH CHĂM SÓC DA', // Thêm vào đây
    'GIỎ HÀNG CỦA BẠN',
    'HỒ SƠ CÁ NHÂN',
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Thanh tiêu đề trên cùng thiết kế tinh giản cho Mobile, không sợ tràn viền
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: _selectedIndex != 0, // Căn giữa tiêu đề ở các trang phụ
        title: Text(
          _titles[_selectedIndex],
          style: TextStyle(
            color: AppColors.accent,
            fontWeight: FontWeight.bold,
            letterSpacing: _selectedIndex == 0 ? 1.5 : 0.5,
            fontSize: _selectedIndex == 0 ? 18 : 15,
          ),
        ),
      ),
      
      // Nội dung màn hình thay đổi linh hoạt theo Tab đang chọn
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),

      // Thanh điều hướng dưới đáy màn hình chuẩn Mobile toàn diện
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, -2),
            )
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed, // Giữ cố định kích thước khi có từ 4 tabs trở lên
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primaryDark,
          unselectedItemColor: AppColors.textDark.withOpacity(0.6),
          // Giảm nhẹ kích thước chữ xuống 9.5 để 7 tabs dàn hàng ngang cân đối hơn
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 9.5),
          unselectedLabelStyle: const TextStyle(fontSize: 9.5),
          iconSize: 19, // Điều chỉnh từ 22 xuống 19 giúp giao diện siêu gọn gàng không bị chật chội
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Trang chủ',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.spa_outlined),
              activeIcon: Icon(Icons.spa_rounded),
              label: 'Sản phẩm',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.menu_book_outlined),
              activeIcon: Icon(Icons.menu_book_rounded),
              label: 'Kiến thức',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.quiz_outlined),
              activeIcon: Icon(Icons.quiz_rounded),
              label: 'Trắc nghiệm',
            ),
            // Đã thêm tab Đặt lịch ở đây
            BottomNavigationBarItem(
              icon: Icon(Icons.event_available_outlined),
              activeIcon: Icon(Icons.event_available_rounded),
              label: 'Đặt lịch',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag_outlined),
              activeIcon: Icon(Icons.shopping_bag_rounded),
              label: 'Giỏ hàng',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Hồ sơ',
            ),
          ],
        ),
      ),
    );
  }
}