import 'package:flutter/material.dart';

import '../../api/api_service.dart';
import '../../api/think_tool_definitions.dart';
import '../../theme/kiwi_theme.dart';

class ThinkingToolSessionDetailScreen extends StatefulWidget {
  final int recordId;
  final int sessionId;

  const ThinkingToolSessionDetailScreen({
    super.key,
    required this.recordId,
    required this.sessionId,
  });

  @override
  State<ThinkingToolSessionDetailScreen> createState() =>
      _ThinkingToolSessionDetailScreenState();
}

class _ThinkingToolSessionDetailScreenState extends State<ThinkingToolSessionDetailScreen> {
  bool _isLoading = true;
  String? _loadError;
  Map<String, dynamic>? _detail;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    final detail = await ApiService().getThinkingToolSessionDetail(
      widget.recordId,
      widget.sessionId,
    );

    if (!mounted) return;
    setState(() {
      _detail = detail;
      _isLoading = false;
      if (detail == null) _loadError = '기록을 불러오지 못했습니다.';
    });
  }

  String _formatDate(String? createdAt) {
    if (createdAt == null || createdAt.length < 10) return '';
    return createdAt.substring(0, 10).replaceAll('-', '.');
  }

  @override
  Widget build(BuildContext context) {
    final toolCode = _detail?['toolCode']?.toString() ?? '';
    final tool = findThinkToolDefinition(toolCode);
    final title = tool?.title ?? '생각 정리';

    return Scaffold(
      backgroundColor: KiwiColors.surface,
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: KiwiColors.surface,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: KiwiColors.primary))
          : _loadError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_loadError!, style: const TextStyle(color: KiwiColors.textSecondary)),
                        const SizedBox(height: 16),
                        KiwiPrimaryButton(label: '다시 시도', onPressed: _loadDetail, fullWidth: false),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoCard(),
                      const SizedBox(height: 20),
                      ..._buildAnswerCards(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildInfoCard() {
    final tagName = _detail?['tagName']?.toString() ?? '';
    final createdAt = _formatDate(_detail?['createdAt']?.toString());
    final before = _detail?['beforeEmotionScore'];
    final after = _detail?['afterEmotionScore'];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (tagName.isNotEmpty) ...[
            const Text('태그', style: TextStyle(fontSize: 12, color: KiwiColors.textHint)),
            const SizedBox(height: 4),
            Text(
              tagName,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
          ],
          if (createdAt.isNotEmpty) ...[
            const Text('작성일', style: TextStyle(fontSize: 12, color: KiwiColors.textHint)),
            const SizedBox(height: 4),
            Text(createdAt, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 16),
          ],
          const Text('기분 변화', style: TextStyle(fontSize: 12, color: KiwiColors.textHint)),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildEmotionChip('활동 전', before),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.arrow_forward_rounded, size: 18, color: KiwiColors.textHint),
              ),
              _buildEmotionChip('활동 후', after),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmotionChip(String label, dynamic score) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: KiwiColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: KiwiColors.textHint)),
          Text(
            '${score ?? '-'}점',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: KiwiColors.primary),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildAnswerCards() {
    final answers = (_detail?['answers'] as List? ?? [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    return answers.map((answer) {
      final inputType = answer['inputType']?.toString() ?? 'TEXT';
      if (inputType == 'GUIDE') return const SizedBox.shrink();

      final questionText = answer['questionText']?.toString() ?? '질문';
      final answerText = answer['answerText']?.toString();
      final answerValue = answer['answerValue'];

      String valueText;
      if (inputType == 'SLIDER') {
        valueText = answerValue != null ? '$answerValue점' : '-';
      } else {
        valueText = (answerText != null && answerText.isNotEmpty) ? answerText : '-';
      }

      if (valueText == '-') return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                questionText,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: KiwiColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                valueText,
                style: const TextStyle(fontSize: 15, height: 1.5, color: KiwiColors.textPrimary),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }
}
