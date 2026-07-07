// lib/views/user/payment_screen.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.accent, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('PHƯƠNG THỨC THANH TOÁN', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 15)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildPaymentOption(Icons.money_outlined, 'Thanh toán khi nhận hàng (COD)', 'Thanh toán bằng tiền mặt khi nhận được hàng.', true),
          _buildPaymentOption(Icons.account_balance_outlined, 'Chuyển khoản ngân hàng', 'Sắp ra mắt', false),
          _buildPaymentOption(Icons.payment_outlined, 'Ví MoMo', 'Sắp ra mắt', false),
          _buildPaymentOption(Icons.credit_card_outlined, 'Thẻ VISA/Mastercard', 'Sắp ra mắt', false),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.teal.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.teal.withOpacity(0.2)),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded, color: Colors.teal, size: 18),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Hiện tại GLOW Skincare hỗ trợ thanh toán COD. Các phương thức khác sẽ sớm được tích hợp.',
                    style: TextStyle(fontSize: 12, color: Colors.teal),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(IconData icon, String title, String subtitle, bool isAvailable) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isAvailable ? AppColors.primary : Colors.grey.shade200, width: isAvailable ? 1.5 : 1),
      ),
      child: ListTile(
        leading: Icon(icon, color: isAvailable ? AppColors.accent : Colors.grey, size: 24),
        title: Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isAvailable ? AppColors.accent : Colors.grey)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 11, color: isAvailable ? Colors.teal : Colors.grey)),
        trailing: isAvailable
            ? const Icon(Icons.check_circle_rounded, color: Colors.teal, size: 20)
            : const Icon(Icons.lock_outline_rounded, color: Colors.grey, size: 18),
      ),
    );
  }
}