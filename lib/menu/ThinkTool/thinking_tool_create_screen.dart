import 'package:flutter/material.dart';

import '../../api/api_service.dart';
import '../../api/think_tool_codes.dart';
import '../../api/think_tool_definitions.dart';
import '../../theme/kiwi_theme.dart';
import 'meditation_calm_screen.dart';
import 'thinking_tool_questions_screen.dart';

class ThinkingToolCreateScreen extends StatefulWidget {
  const ThinkingToolCreateScreen({super.key});

  @override
  State<ThinkingToolCreateScreen> createState() => _ThinkingToolCreateScreenState();
}

class _ThinkingToolCreateScreenState extends State<ThinkingToolCreateScreen> {
  bool _isLoadingTags = true;
  String? _tagLoadError;
  List<Map<String, dynamic>> _tags = [];

  int? _selectedTagId;
  String? _selectedTagName;

  @override
  void initState() {
    super.initState();
    _loadTags();
  }

  Future<void> _loadTags() async {
    setState(() {
      _isLoadingTags = true;
      _tagLoadError = null;
    });

    final tags = await ApiService().getThinkingToolTags();
    if (!mounted) return;

    setState(() {
      _tags = tags;
      _isLoadingTags = false;
      if (tags.isEmpty) _tagLoadError = '태그를 불러오지 못했습니다.';
    });
  }

  void _selectTag(int tagId, String tagName) {
    setState(() {
      _selectedTagId = tagId;
      _selectedTagName = tagName;
    });
  }

  Future<void> _openTool(ThinkToolDefinition tool) async {
    final tagId = _selectedTagId;
    final tagName = _selectedTagName;
    if (tagId == null || tagName == null) return;

    bool? created;
    if (tool.code == ThinkToolCodes.breathStabilize) {
      created = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) => MeditationCalmScreen(tagId: tagId, tagName: tagName),
        ),
      );
    } else {
      created = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) => ThinkingToolQuestionsScreen(
            tagId: tagId,
            tagName: tagName,
            toolCode: tool.code,
          ),
        ),
      );
    }

    if (created == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('새 생각 정리', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoadingTags
          ? const Center(child: CircularProgressIndicator(color: KiwiColors.primary))
          : _tagLoadError != null
              ? _buildTagError()
              : _selectedTagId == null
                  ? _buildTagSelection()
                  : _buildToolSelection(),
    );
  }

  Widget _buildTagError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_tagLoadError!, style: const TextStyle(color: KiwiColors.textSecondary)),
            const SizedBox(height: 16),
            KiwiPrimaryButton(label: '다시 시도', onPressed: _loadTags, fullWidth: false),
          ],
        ),
      ),
    );
  }

  Widget _buildTagSelection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const KiwiSectionLabel(text: '1. 태그 선택'),
          const SizedBox(height: 8),
          const Text(
            '지금 생각을 정리할 주제를 골라 주세요.',
            style: TextStyle(color: KiwiColors.textHint, fontSize: 14),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _tags.map((tag) {
              final tagId = int.tryParse('${tag['tagId']}');
              final name = tag['name']?.toString() ?? '';
              if (tagId == null || name.isEmpty) return const SizedBox.shrink();

              return GestureDetector(
                onTap: () => _selectTag(tagId, name),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                    color: KiwiColors.surface,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: KiwiColors.border),
                  ),
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: KiwiColors.textPrimary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildToolSelection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: KiwiColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('선택한 태그', style: TextStyle(fontSize: 12, color: KiwiColors.textHint)),
                      const SizedBox(height: 4),
                      Text(
                        _selectedTagName ?? '',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: KiwiColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _selectedTagId = null;
                    _selectedTagName = null;
                  }),
                  child: const Text('변경'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const KiwiSectionLabel(text: '2. 도구 선택'),
          const SizedBox(height: 8),
          const Text(
            '사용할 생각 정리 도구를 골라 주세요.',
            style: TextStyle(color: KiwiColors.textHint, fontSize: 14),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.9,
            ),
            itemCount: thinkToolDefinitions.length,
            itemBuilder: (context, index) {
              final tool = thinkToolDefinitions[index];
              return GestureDetector(
                onTap: () => _openTool(tool),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: KiwiColors.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(tool.icon, color: KiwiColors.primary, size: 40),
                      const SizedBox(height: 16),
                      Text(
                        tool.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
