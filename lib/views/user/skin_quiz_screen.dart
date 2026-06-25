// lib/views/user/skin_quiz_screen.dart
import 'package:flutter/material.dart';
import 'package:web_skincare_app/constants/colors.dart';
import 'package:web_skincare_app/services/quiz_service.dart';

class SkinQuizScreen extends StatefulWidget {
  const SkinQuizScreen({super.key});

  @override
  State<SkinQuizScreen> createState() => _SkinQuizScreenState();
}

class _SkinQuizScreenState extends State<SkinQuizScreen> {
  final QuizService _quizService = QuizService();

  // Mỗi câu hỏi có 3 đáp án, mỗi đáp án ứng với 1 loại da: 0 = Da dầu, 1 = Da khô, 2 = Da thường
  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'Sau khi rửa mặt 30 phút không thoa gì, bạn cảm thấy da mình như thế nào?',
      'options': [
        'Bắt đầu đổ dầu bóng loáng ở vùng mũi và trán.',
        'Da khô căng, có cảm giác hơi ngứa hoặc bong da.',
        'Bình thường, không quá khô cũng không quá dầu.',
      ],
    },
    {
      'question': 'Lỗ chân lông trên da bạn thường như thế nào?',
      'options': [
        'To, dễ nhìn thấy, đặc biệt ở vùng mũi và 2 bên má.',
        'Nhỏ, khó nhìn thấy bằng mắt thường.',
        'Vừa phải, chỉ to hơn ở vùng mũi.',
      ],
    },
    {
      'question': 'Vào buổi trưa, da bạn thường gặp tình trạng gì?',
      'options': [
        'Đổ dầu nhiều, phải thấm dầu hoặc rửa mặt lại.',
        'Da vẫn khô, đôi khi bong tróc nhẹ.',
        'Da khá ổn định, ít thay đổi so với buổi sáng.',
      ],
    },
    {
      'question': 'Bạn có thường bị mụn không?',
      'options': [
        'Có, thường xuyên bị mụn đầu đen, mụn viêm.',
        'Hiếm khi bị mụn, nhưng da dễ kích ứng đỏ.',
        'Thỉnh thoảng bị mụn nhẹ, không thường xuyên.',
      ],
    },
  ];

  // Lưu đáp án đã chọn cho từng câu, -1 là chưa chọn
  late List<int> _selectedAnswers;

  @override
  void initState() {
    super.initState();
    _selectedAnswers = List.filled(_questions.length, -1);
  }

  void _checkQuizResult() {
    if (_selectedAnswers.contains(-1)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng trả lời tất cả các câu hỏi trước khi xem kết quả!')),
      );
      return;
    }

    // Đếm số lần xuất hiện của mỗi loại da (0: dầu, 1: khô, 2: thường)
    final counts = [0, 0, 0];
    for (var answer in _selectedAnswers) {
      counts[answer]++;
    }
    final maxCount = counts.reduce((a, b) => a > b ? a : b);
    final dominantType = counts.indexOf(maxCount);

    String skinType;
    String resultMessage;
    switch (dominantType) {
      case 0:
        skinType = 'Da dầu';
        resultMessage = 'Da bạn thuộc nhóm DA DẦU, dễ đổ bóng và lỗ chân lông to. Khuyên dùng sản phẩm kiềm dầu, gel rửa mặt sạch sâu, kem dưỡng dạng gel nhẹ.';
        break;
      case 1:
        skinType = 'Da khô';
        resultMessage = 'Da bạn thuộc nhóm DA KHÔ, dễ căng và bong tróc. Khuyên dùng Serum cấp ẩm chuyên sâu, kem dưỡng giàu dưỡng chất, tránh sản phẩm có cồn.';
        break;
      default:
        skinType = 'Da thường';
        resultMessage = 'Da bạn thuộc nhóm DA THƯỜNG, cân bằng tốt. Duy trì chu trình skincare cơ bản: làm sạch - cấp ẩm - chống nắng hàng ngày.';
    }

    // Lưu kết quả lên Firestore
    _quizService.saveResult(dominantType, skinType);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.stars_rounded, color: Colors.amber),
            SizedBox(width: 8),
            Text('KẾT QUẢ TEST', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent)),
          ],
        ),
        content: Text(resultMessage, style: const TextStyle(fontSize: 13, height: 1.4)),
        actions: [
          // Nút Đóng bằng ElevatedButton nền đen chữ trắng nổi bật
          Padding(
            padding: const EdgeInsets.only(bottom: 8, right: 8),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black, // Nền đen tương phản mạnh
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Đóng', 
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFBFBFB),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int qIndex = 0; qIndex < _questions.length; qIndex++) ...[
              Text(
                'Câu hỏi ${qIndex + 1}: ${_questions[qIndex]['question']}',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.accent, height: 1.4),
              ),
              const SizedBox(height: 12),
              for (int oIndex = 0; oIndex < (_questions[qIndex]['options'] as List).length; oIndex++)
                _buildAnswerOption(qIndex, oIndex, _questions[qIndex]['options'][oIndex]),
              const SizedBox(height: 24),
            ],
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: _checkQuizResult,
                child: const Text('GỬI ĐÁP ÁN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerOption(int questionIndex, int optionIndex, String text) {
    bool isSelected = _selectedAnswers[questionIndex] == optionIndex;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isSelected ? AppColors.primary : Colors.grey.shade200, width: isSelected ? 1.5 : 1),
      ),
      child: ListTile(
        leading: Icon(
          isSelected ? Icons.check_circle_rounded : Icons.radio_button_off_rounded,
          color: isSelected ? AppColors.primary : Colors.grey,
        ),
        title: Text(text, style: const TextStyle(fontSize: 13, color: AppColors.textDark)),
        onTap: () {
          setState(() {
            _selectedAnswers[questionIndex] = optionIndex;
          });
        },
      ),
    );
  }
}