// lib/views/user/address_screen.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/models/address.dart';
import 'package:web_skincare_app/services/address_service.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  final AddressService _addressService = AddressService();

  void _showAddressFormDialog({Address? existing}) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: existing?.name ?? '');
    final phoneController = TextEditingController(text: existing?.phone ?? '');
    final streetController = TextEditingController(text: existing?.street ?? '');
    final districtController = TextEditingController(text: existing?.district ?? '');
    final cityController = TextEditingController(text: existing?.city ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          existing == null ? 'Thêm địa chỉ mới' : 'Sửa địa chỉ',
          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent),
        ),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  validator: (v) => (v == null || v.isEmpty) ? 'Nhập họ tên' : null,
                  decoration: const InputDecoration(labelText: 'Họ tên người nhận'),
                ),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  validator: (v) => (v == null || v.isEmpty) ? 'Nhập số điện thoại' : null,
                  decoration: const InputDecoration(labelText: 'Số điện thoại'),
                ),
                TextFormField(
                  controller: streetController,
                  validator: (v) => (v == null || v.isEmpty) ? 'Nhập địa chỉ' : null,
                  decoration: const InputDecoration(labelText: 'Số nhà, tên đường'),
                ),
                TextFormField(
                  controller: districtController,
                  validator: (v) => (v == null || v.isEmpty) ? 'Nhập quận/huyện' : null,
                  decoration: const InputDecoration(labelText: 'Quận/Huyện'),
                ),
                TextFormField(
                  controller: cityController,
                  validator: (v) => (v == null || v.isEmpty) ? 'Nhập tỉnh/thành phố' : null,
                  decoration: const InputDecoration(labelText: 'Tỉnh/Thành phố'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final address = Address(
                  id: existing?.id ?? '',
                  name: nameController.text.trim(),
                  phone: phoneController.text.trim(),
                  street: streetController.text.trim(),
                  district: districtController.text.trim(),
                  city: cityController.text.trim(),
                  isDefault: existing?.isDefault ?? false,
                );

                try {
                  if (existing == null) {
                    await _addressService.addAddress(address);
                  } else {
                    await _addressService.updateAddress(existing.id, address);
                  }
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(existing == null ? 'Đã thêm địa chỉ!' : 'Đã cập nhật địa chỉ!')),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
                }
              }
            },
            child: const Text('Lưu', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(Address address) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Xóa địa chỉ?'),
        content: Text('Bạn có chắc muốn xóa địa chỉ của "${address.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await _addressService.deleteAddress(address.id);
              if (!context.mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa địa chỉ.')));
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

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
        title: const Text('SỔ ĐỊA CHỈ', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 15)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, color: AppColors.accent),
            onPressed: () => _showAddressFormDialog(),
          ),
        ],
      ),
      body: StreamBuilder<List<Address>>(
        stream: _addressService.getAddresses(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final addresses = snapshot.data!;
          if (addresses.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.location_off_outlined, size: 50, color: Colors.grey),
                  const SizedBox(height: 12),
                  const Text('Chưa có địa chỉ nào.', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
                    onPressed: () => _showAddressFormDialog(),
                    icon: const Icon(Icons.add, color: Colors.white, size: 18),
                    label: const Text('Thêm địa chỉ mới', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: addresses.map((a) => _buildAddressCard(a)).toList(),
          );
        },
      ),
    );
  }

  Widget _buildAddressCard(Address a) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: a.isDefault ? AppColors.primary : Colors.grey.shade200, width: a.isDefault ? 1.5 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(a.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.accent)),
                    if (a.isDefault) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                        child: const Text('Mặc định', style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold)),
                      ),
                    ]
                  ],
                ),
                Row(
                  children: [
                    IconButton(icon: const Icon(Icons.edit_outlined, size: 18, color: Colors.blue), onPressed: () => _showAddressFormDialog(existing: a)),
                    IconButton(icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red), onPressed: () => _confirmDelete(a)),
                  ],
                )
              ],
            ),
            Text(a.phone, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(a.fullAddress, style: const TextStyle(fontSize: 13)),
            if (!a.isDefault) ...[
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => _addressService.setDefault(a.id),
                child: const Text('Đặt làm mặc định', style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600)),
              ),
            ]
          ],
        ),
      ),
    );
  }
}