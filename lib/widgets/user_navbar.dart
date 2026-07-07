// lib/widgets/user_navbar.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/views/user/home_screen.dart';
import 'package:web_skincare_app/views/user/products_list_screen.dart';
import 'package:web_skincare_app/views/user/book_appointment_screen.dart';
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

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _switchToTab(int index) {
    setState(() => _selectedIndex = index);
  }

  final List<String> _titles = [
    'GLOW SKINCARE',
    'DANH SÁCH SẢN PHẨM',
    'ĐẶT LỊCH CHĂM SÓC DA',
    'GIỎ HÀNG CỦA BẠN',
    'HỒ SƠ CÁ NHÂN',
  ];

  @override
  Widget build(BuildContext context) {
    // Đã cập nhật bổ sung callback onGoToAppointment cho HomeScreen tại đây
    final List<Widget> screens = [
      HomeScreen(
        onGoToProducts: () => _switchToTab(1),
        onGoToAppointment: () => _switchToTab(2), // tab Đặt lịch là index 2
      ),
      const ProductsListScreen(),
      const BookAppointmentScreen(),
      const CartScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: _selectedIndex != 0,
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
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primaryDark,
          unselectedItemColor: AppColors.textDark.withOpacity(0.6),
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          iconSize: 21,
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