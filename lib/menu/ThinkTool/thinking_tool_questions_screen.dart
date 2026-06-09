import 'package:flutter/material.dart';

import '../../api/api_service.dart';
import '../../api/think_tool_definitions.dart';
import '../../theme/kiwi_theme.dart';

class ThinkingToolQuestionsScreen extends StatefulWidget {
  final int tagId;
  final String tagName;
  final String toolCode;

  const ThinkingToolQuestionsScreen({
    super.key,
    required this.tagId,
    required this.tagName,
    required this.toolCode,
  });

  @override
  State<ThinkingToolQuestionsScreen> createState() => _ThinkingToolQuestionsScreenState();
}

class _ThinkingToolQuestionsScreenState extends State<ThinkingToolQuestionsScreen> {
  bool _isLoading = true;
  bool _isSaving = false;
  String? _loadError;

  List<Map<String, dynamic>> _questions = [];
  final Map<int, TextEditingController> _textControllers = {};
  final Map<int, double> _sliderValues = {};

  double _beforeEmotion = 5;
  double _afterEmotion = 7;

  ThinkToolDefinition? get _tool => findThinkToolDefinition(widget.toolCode);

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    final questions = await ApiService().getThinkingToolQuestions(widget.toolCode);
    if (!mounted) return;

    if (questions.isEmpty) {
      setState(() {
        _isLoading = false;
        _loadError = '질문을 불러오지 못했습니다.';
      });
      return;
    }

    for (final controller in _textControllers.values) {
      controller.dispose();
    }
    _textControllers.clear();
    _sliderValues.clear();

    for (final question in questions) {
      final questionId = int.tryParse('${question['questionId']}');
      if (questionId == null) continue;

      final inputType = question['inputType']?.toString() ?? 'TEXT';
      if (inputType == 'TEXT') {
        _textControllers[questionId] = TextEditingController();
      } else if (inputType == 'SLIDER') {
        _sliderValues[questionId] = 50;
      }
    }

    setState(() {
      _questions = questions;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    for (final controller in _textControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _validateAnswers() {
    for (final question in _questions) {
      final inputType = question['inputType']?.toString() ?? 'TEXT';
      if (inputType == 'GUIDE' || inputType == 'CHECKBOX') continue;
      if (question['isRequired'] != true) continue;

      final questionId = int.tryParse('${question['questionId']}');
      if (questionId == null) continue;

      if (inputType == 'TEXT') {
        final text = _textControllers[questionId]?.text.trim() ?? '';
        if (text.isEmpty) {
          return '${question['questionText'] ?? '필수 질문'}에 답변해 주세요.';
        }
      } else if (inputType == 'SLIDER') {
        if (!_sliderValues.containsKey(questionId)) {
          return '${question['questionText'] ?? '필수 질문'}에 답변해 주세요.';
        }
      }
    }
    return null;
  }

  Map<int, dynamic> _collectAnswers() {
    final answers = <int, dynamic>{};

    for (final question in _questions) {
      final questionId = int.tryParse('${question['questionId']}');
      if (questionId == null) continue;

      final inputType = question['inputType']?.toString() ?? 'TEXT';
      if (inputType == 'TEXT') {
        final text = _textControllers[questionId]?.text.trim() ?? '';
        if (text.isNotEmpty) {
          answers[questionId] = text;
        }
      } else if (inputType == 'SLIDER') {
        answers[questionId] = _sliderValues[questionId]?.round() ?? 50;
      }
    }

    return answers;
  }

  Future<void> _save() async {
    final validationError = _validateAnswers();
    if (validationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(validationError)));
      return;
    }

    setState(() => _isSaving = true);

    final success = await ApiService().saveThinkingToolSessionWithAnswers(
      tagId: widget.tagId,
      toolCode: widget.toolCode,
      answersByQuestionId: _collectAnswers(),
      beforeEmotionScore: _beforeEmotion.round(),
      afterEmotionScore: _afterEmotion.round(),
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('저장에 실패했습니다. 다시 시도해 주세요.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('생각 정리가 저장되었습니다.')),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final toolTitle = _tool?.title ?? '생각 정리';

    return Scaffold(
      backgroundColor: KiwiColors.surface,
      appBar: AppBar(
        title: Text(
          toolTitle,
          style: const TextStyle(fontWeight: FontWeight.bold, color: KiwiColors.textPrimary),
        ),
        backgroundColor: KiwiColors.surface,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: KiwiColors.primary))
          : _loadError != null
              ? _buildErrorState()
              : GestureDetector(
                  onTap: () => FocusScope.of(context).unfocus(),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildTagBadge(),
                              const SizedBox(height: 20),
                              ..._questions.map(_buildQuestionWidget),
                              const SizedBox(height: 12),
                              _buildEmotionSection(),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        child: KiwiPrimaryButton(
                          label: _isSaving ? '저장 중...' : '저장하기',
                          onPressed: _isSaving ? null : _save,
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: KiwiColors.textHint),
            const SizedBox(height: 16),
            Text(
              _loadError ?? '오류가 발생했습니다.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: KiwiColors.textSecondary),
            ),
            const SizedBox(height: 20),
            KiwiPrimaryButton(label: '다시 시도', onPressed: _loadQuestions, fullWidth: false),
          ],
        ),
      ),
    );
  }

  Widget _buildTagBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.label_outline, size: 18, color: KiwiColors.primary),
          const SizedBox(width: 8),
          Text(
            widget.tagName,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: KiwiColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionWidget(Map<String, dynamic> question) {
    final inputType = question['inputType']?.toString() ?? 'TEXT';
    if (inputType == 'CHECKBOX') return const SizedBox.shrink();

    final questionId = int.tryParse('${question['questionId']}');
    final questionText = question['questionText']?.toString() ?? '';
    final displayOrder = int.tryParse('${question['displayOrder']}') ?? 0;
    final isRequired = question['isRequired'] == true;

    if (inputType == 'GUIDE') {
      return Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xffe8f3ff),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline_rounded, color: KiwiColors.primary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  questionText,
                  style: const TextStyle(
                    color: Color(0xff1b64da),
                    fontSize: 14,
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: KiwiColors.border),
                ),
                child: Text(
                  'Q$displayOrder',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: KiwiColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  questionText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: KiwiColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          if (isRequired)
            const Padding(
              padding: EdgeInsets.only(top: 6, left: 2),
              child: Text(
                '필수',
                style: TextStyle(fontSize: 12, color: KiwiColors.primary),
              ),
            ),
          const SizedBox(height: 12),
          if (inputType == 'TEXT' && questionId != null)
            TextField(
              controller: _textControllers[questionId],
              maxLines: null,
              minLines: 3,
              style: const TextStyle(fontSize: 15, height: 1.5),
              decoration: kiwiInputDecoration(hint: '답변을 입력해 주세요'),
            )
          else if (inputType == 'SLIDER' && questionId != null)
            _buildQuestionSlider(questionId),
        ],
      ),
    );
  }

  Widget _buildQuestionSlider(int questionId) {
    final value = _sliderValues[questionId] ?? 50;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            '${value.round()}',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: KiwiColors.primary,
            ),
          ),
          Slider(
            value: value,
            min: 0,
            max: 100,
            divisions: 100,
            label: value.round().toString(),
            onChanged: (next) => setState(() => _sliderValues[questionId] = next),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0', style: TextStyle(color: KiwiColors.textHint, fontSize: 12)),
              Text('100', style: TextStyle(color: KiwiColors.textHint, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmotionSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const KiwiSectionLabel(text: '활동 전후 기분'),
          const SizedBox(height: 8),
          const Text(
            '0점이 가장 나쁨, 10점이 가장 좋음',
            style: TextStyle(fontSize: 13, color: KiwiColors.textHint),
          ),
          const SizedBox(height: 20),
          _buildEmotionSlider(
            label: '활동 전',
            value: _beforeEmotion,
            onChanged: (value) => setState(() => _beforeEmotion = value),
          ),
          const SizedBox(height: 16),
          _buildEmotionSlider(
            label: '활동 후',
            value: _afterEmotion,
            onChanged: (value) => setState(() => _afterEmotion = value),
          ),
        ],
      ),
    );
  }

  Widget _buildEmotionSlider({
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('${value.round()}점', style: const TextStyle(color: KiwiColors.primary)),
          ],
        ),
        Slider(
          value: value,
          min: 0,
          max: 10,
          divisions: 10,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
