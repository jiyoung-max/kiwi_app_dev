import 'package:flutter/material.dart';
import '../../api/api_service.dart';
import '../../api/think_tool_codes.dart';

class WorstCaseAnalysisScreen extends StatefulWidget {
  const WorstCaseAnalysisScreen({super.key});

  @override
  State<WorstCaseAnalysisScreen> createState() => _WorstCaseAnalysisScreenState();
}

class _WorstCaseAnalysisScreenState extends State<WorstCaseAnalysisScreen> {
  final TextEditingController _worstScenarioController = TextEditingController();
  final TextEditingController _copeStrategyController = TextEditingController();
  final TextEditingController _evaluationController = TextEditingController();
  double _probability = 50.0;

  @override
  void dispose() {
    _worstScenarioController.dispose();
    _copeStrategyController.dispose();
    _evaluationController.dispose();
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
          '최악의 생각 살펴보기',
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
                        '막연한 두려움을 마주하고 구체적인 대책을 세우면 불안은 자연스럽게 줄어듭니다.',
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
                question: '상상할 수 있는 최악의 시나리오는 무엇인가요?',
                hint: '예: 이번 발표를 완전히 망쳐서 모두가 나를 무능하게 볼 것 같다',
                controller: _worstScenarioController,
              ),
              const SizedBox(height: 28),
              Column(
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
                          'Q2',
                          style: TextStyle(
                            color: Color(0xff4e5968),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        '최악의 시나리오가 발생할 확률은?',
                        style: TextStyle(
                          color: Color(0xff191f28),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${_probability.round()}%',
                        style: const TextStyle(
                          color: Color(0xff3182f6),
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Slider(
                        value: _probability,
                        min: 0,
                        max: 100,
                        activeColor: const Color(0xff3182f6),
                        inactiveColor: const Color(0xffe5e8eb),
                        onChanged: (value) {
                          setState(() {
                            _probability = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
              const SizedBox(height: 28),
              _buildQuestionField(
                step: '3',
                question: '이것을 어떤 식으로 대처할 수 있나요?',
                hint: '예: 대본을 더 철저히 준비하고, 실수했을 때 자연스럽게 넘길 멘트를 미리 적어둔다',
                controller: _copeStrategyController,
              ),
              const SizedBox(height: 28),
              _buildQuestionField(
                step: '4',
                question: '생각만큼 최악인가요?',
                hint: '예: 실수해도 점수가 조금 깎일 뿐 인생이 무너지지 않고 만회할 기회는 있다',
                controller: _evaluationController,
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
                      toolCode: ThinkToolCodes.worstThought,
                      textAnswers: [
                        _worstScenarioController.text,
                        _copeStrategyController.text,
                        _evaluationController.text,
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
      ],
    );
  }
}