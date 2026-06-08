import 'package:flutter/material.dart';
import '../../api/api_service.dart';
import '../../theme/kiwi_theme.dart';
import 'diary_display.dart';
import 'diary_keyword_section.dart';

class DiaryAddScreen extends StatefulWidget {
  final int recordId;
  final String initialTitle;
  final String initialContent;
  final List<String> initialKeywords;
  final int moodScore;

  const DiaryAddScreen({
    Key? key,
    required this.recordId,
    required this.initialTitle,
    required this.initialContent,
    required this.moodScore,
    this.initialKeywords = const [],
  }) : super(key: key);

  @override
  _DiaryAddScreenState createState() => _DiaryAddScreenState();
}

class _DiaryAddScreenState extends State<DiaryAddScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  final GlobalKey<DiaryKeywordSectionState> _keywordSectionKey = GlobalKey();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _contentController = TextEditingController(text: widget.initialContent);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    if (_titleController.text.trim().isEmpty || _contentController.text.trim().isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('제목과 3줄 일기를 입력해주세요.')));
      return;
    }

    final keywordState = _keywordSectionKey.currentState;
    if (keywordState == null || keywordState.selectedKeywords.isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('키워드를 하나 이상 선택해주세요.')));
      return;
    }

    setState(() => _isSaving = true);

    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    final keywordIds = await keywordState.resolveSelectedKeywordIds();

    final diarySaved = await ApiService().updateDiary(widget.recordId, title, content);
    final keywordsSaved = keywordIds.isEmpty
        ? true
        : await ApiService().replaceRecordKeywords(widget.recordId, keywordIds);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (diarySaved) {
      if (!keywordsSaved) {
        messenger.showSnackBar(
          const SnackBar(content: Text('일기는 저장됐지만 키워드 저장에 실패했습니다.')),
        );
      }
      navigator.pop(true);
      return;
    }

    messenger.showSnackBar(const SnackBar(content: Text('일기 수정에 실패했습니다.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KiwiColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close, size: 26),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          '일기 수정',
          style: TextStyle(
            color: KiwiColors.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const KiwiSectionLabel(text: '제목'),
              const SizedBox(height: 10),
              TextField(
                controller: _titleController,
                decoration: kiwiInputDecoration(hint: '제목을 입력하세요'),
              ),
              const SizedBox(height: 24),
              const KiwiSectionLabel(text: '키워드'),
              const SizedBox(height: 12),
              DiaryKeywordSection(
                key: _keywordSectionKey,
                initialSelected: widget.initialKeywords.toSet(),
              ),
              const SizedBox(height: 24),
              const KiwiSectionLabel(text: '기분 스코어'),
              const SizedBox(height: 10),
              buildMoodScoreReadOnly(widget.moodScore),
              const SizedBox(height: 24),
              const KiwiSectionLabel(text: '3줄 일기'),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: KiwiColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: KiwiColors.primary, width: 1.5),
                ),
                child: TextField(
                  controller: _contentController,
                  minLines: 3,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: '오늘 기억에 남는 일을 3줄로 써주세요...',
                    hintStyle: TextStyle(color: KiwiColors.textHint),
                    contentPadding: EdgeInsets.all(16),
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              KiwiPrimaryButton(
                label: _isSaving ? '저장 중...' : '수정 완료',
                onPressed: _isSaving ? null : _handleSave,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
