import 'package:flutter/material.dart';
import '../../api/api_service.dart';
import '../../api/think_tool_codes.dart';

class FactVsFeelingScreen extends StatefulWidget {
  const FactVsFeelingScreen({super.key});

  @override
  State<FactVsFeelingScreen> createState() => _FactVsFeelingScreenState();
}

class _FactVsFeelingScreenState extends State<FactVsFeelingScreen> {
  final TextEditingController _feelingController1 = TextEditingController();
  final TextEditingController _factController1 = TextEditingController();
  final TextEditingController _feelingController2 = TextEditingController();
  final TextEditingController _factController2 = TextEditingController();
  final TextEditingController _differenceController = TextEditingController();

  @override
  void dispose() {
    _feelingController1.dispose();
    _factController1.dispose();
    _feelingController2.dispose();
    _factController2.dispose();
    _differenceController.dispose();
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
          '느낌과 사실 나누기',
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
                        '머릿속에서 느껴지는 주관적인 감정(느낌)과 눈에 보이는 객관적인 현상(사실)을 분리해 보세요.',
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
              const Text(
                '내가 느낀 감정 VS 사실',
                style: TextStyle(
                  color: Color(0xff191f28),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildSplitField(
                      label: '느낌 1',
                      hint: '예: 버림받은 느낌',
                      controller: _feelingController1,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSplitField(
                      label: '사실 1',
                      hint: '예: 답장이 하루 없음',
                      controller: _factController1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildSplitField(
                      label: '느낌 2',
                      hint: '예: 날 싫어할 것 같음',
                      controller: _feelingController2,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSplitField(
                      label: '사실 2',
                      hint: '예: 실제 그런 말은 없었음',
                      controller: _factController2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              _buildBottomQuestionField(
                question: '느낌과 사실이 얼마나 다른가요?',
                hint: '예: 감정은 최악의 상황을 상상하고 있었지만, 객관적인 팩트는 단지 연락이 조금 늦어진 것뿐이었다.',
                controller: _differenceController,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final success = await ApiService().saveThinkingToolTextAnswers(
                      toolCode: ThinkToolCodes.emotionFact,
                      textAnswers: [
                        _feelingController1.text,
                        _factController1.text,
                        _feelingController2.text,
                        _factController2.text,
                        _differenceController.text,
                      ],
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

  Widget _buildSplitField({
    required String label,
    required String hint,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xff4e5968),
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.0),
          ),
          child: TextField(
            controller: controller,
            maxLines: null,
            minLines: 3,
            style: const TextStyle(color: Color(0xff191f28), fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Color(0xffb0b8c1), fontSize: 13),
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
      ],
    );
  }

  Widget _buildBottomQuestionField({
    required String question,
    required String hint,
    required TextEditingController controller,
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
              child: const Text(
                'Q',
                style: TextStyle(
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
      ],
    );
  }
}