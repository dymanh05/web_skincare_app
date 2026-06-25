// lib/views/user/book_appointment_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/models/spa_service.dart';
import 'package:web_skincare_app/models/appointment.dart';
import 'package:web_skincare_app/models/app_user.dart';
import 'package:web_skincare_app/services/spa_service_service.dart';
import 'package:web_skincare_app/services/appointment_service.dart';
import 'package:web_skincare_app/services/auth_service.dart';

class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final SpaServiceService _spaServiceService = SpaServiceService();
  final AppointmentService _appointmentService = AppointmentService();
  final AuthService _authService = AuthService();
  final TextEditingController _noteController = TextEditingController();

  SpaService? _selectedService;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isBooking = false;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _handleBook() async {
    if (_selectedService == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng chọn dịch vụ.')));
      return;
    }
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng chọn ngày và giờ hẹn.')));
      return;
    }

    setState(() => _isBooking = true);
    try {
      final AppUser? currentUser = await _authService.getCurrentUserData();
      final appointmentTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );

      final appointment = Appointment(
        id: '',
        userId: FirebaseAuth.instance.currentUser!.uid,
        userName: currentUser?.name ?? 'Khách hàng',
        serviceId: _selectedService!.id,
        serviceName: _selectedService!.name,
        appointmentTime: appointmentTime,
        status: 'Chờ xác nhận',
        note: _noteController.text.trim(),
        createdAt: DateTime.now(),
      );

      await _appointmentService.bookAppointment(appointment);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đặt lịch thành công! Đang chờ xác nhận.'), backgroundColor: Colors.teal),
      );
      setState(() {
        _selectedService = null;
        _selectedDate = null;
        _selectedTime = null;
        _noteController.clear();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFBFBFB),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Chọn dịch vụ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.accent)),
            const SizedBox(height: 8),
            StreamBuilder<List<SpaService>>(
              stream: _spaServiceService.getServices(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final services = snapshot.data!;
                if (services.isEmpty) {
                  return const Text('Chưa có dịch vụ nào.', style: TextStyle(color: Colors.grey));
                }
                return Column(
                  children: services.map((s) => _buildServiceOption(s)).toList(),
                );
              },
            ),
            const SizedBox(height: 20),
            const Text('Chọn ngày hẹn', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.accent)),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.accent),
                    const SizedBox(width: 10),
                    Text(
                      _selectedDate == null
                          ? 'Chọn ngày'
                          : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Chọn giờ hẹn', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.accent)),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickTime,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    const Icon(Icons.access_time_outlined, size: 18, color: AppColors.accent),
                    const SizedBox(width: 10),
                    Text(
                      _selectedTime == null ? 'Chọn giờ' : _selectedTime!.format(context),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Ghi chú (không bắt buộc)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.accent)),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Ví dụ: da đang bị mụn viêm, cần tư vấn thêm...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                onPressed: _isBooking ? null : _handleBook,
                child: _isBooking
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                    : const Text('XÁC NHẬN ĐẶT LỊCH', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceOption(SpaService s) {
    final isSelected = _selectedService?.id == s.id;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isSelected ? AppColors.primary : Colors.grey.shade200, width: isSelected ? 1.5 : 1),
      ),
      child: ListTile(
        leading: Icon(isSelected ? Icons.check_circle_rounded : Icons.radio_button_off_rounded, color: isSelected ? AppColors.primary : Colors.grey),
        title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        subtitle: Text('${s.description}\n${s.price} • ${s.durationMinutes} phút', style: const TextStyle(fontSize: 11)),
        isThreeLine: true,
        onTap: () => setState(() => _selectedService = s),
      ),
    );
  }
}