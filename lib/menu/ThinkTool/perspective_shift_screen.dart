import 'package:flutter/material.dart';
import '../../api/api_service.dart';
import '../../api/think_tool_codes.dart';

class PerspectiveShiftScreen extends StatefulWidget {
  const PerspectiveShiftScreen({super.key});

  @override
  State<PerspectiveShiftScreen> createState() => _PerspectiveShiftScreenState();
}

class _PerspectiveShiftScreenState extends State<PerspectiveShiftScreen> {
  final TextEditingController _friendAdviceController = TextEditingController();
  final TextEditingController _changeThoughtController = TextEditingController();

  @override
  void dispose() {
    _friendAdviceController.dispose();
    _changeThoughtController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xfff2f4f6),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xff4e5968)),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          '다른 시선에서 바라보기',
          style: TextStyle(
            color: Color(0xff191f28),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: const Color(0xffe8f3ff),
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: Color(0xff3182f6)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '나에게는 엄격하지만 친구에게는 너그러울 때가 있습니다. 제3자의 눈으로 상황을 바라보세요.',
                        style: TextStyle(
                          color: const Color(0xff1b64da),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildQuestionField(
                step: '1',
                question: '만약 친구가 같은 경험을 했다면 어떻게 말해줄건가요?',
                hint: '예: 너무 네 탓하지 마, 그럴 만한 사정이 있었겠지라고 해줄 것 같다',
                controller: _friendAdviceController,
              ),
              _buildQuestionField(
                step: '2',
                question: '조언을 하면서 전과 생각이 달라졌나요?',
                hint: '예: 친구에게 말하듯 나에게도 조금 더 관대해질 필요가 있다고 느꼈다',
                controller: _changeThoughtController,
                isLast: true,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final success = await ApiService().saveThinkingToolTextAnswers(
                      toolCode: ThinkToolCodes.newPerspective,
                      textAnswers: [_friendAdviceController.text, _changeThoughtController.text],
                    );
                    if (!context.mounted) return;
                    messenger.showSnackBar(SnackBar(
                      content: Text(success ? '생각 정리가 저장되었습니다.' : '저장에 실패했습니다.'),
                    ));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff3182f6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    '저장하기',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionField({
    required String step,
    required String question,
    required String hint,
    required TextEditingController controller,
    bool isLast = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xfff2f4f6),
                border: Border.all(color: const Color(0xffd1d6db)),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'Q$step',
                style: const TextStyle(
                  color: Color(0xff4e5968),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                question,
                style: const TextStyle(
                  color: Color(0xff191f28),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.0),
          ),
          child: TextField(
            controller: controller,
            maxLines: null,
            minLines: 3,
            style: const TextStyle(color: Color(0xff191f28), fontSize: 15),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Color(0xffb0b8c1), fontSize: 14),
              contentPadding: const EdgeInsets.all(16.0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.0),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.0),
                borderSide: const BorderSide(color: Color(0xff3182f6), width: 1.5),
              ),
            ),
          ),
        ),
        if (!isLast) const SizedBox(height: 28),
      ],
    );
  }
}