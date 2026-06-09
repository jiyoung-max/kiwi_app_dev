import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../api/daily_session.dart';
import '../menu/Diary/diary_display.dart';
import '../theme/kiwi_theme.dart';
import 'daily_flow_actions.dart';

class Daily3DiaryScreen extends StatefulWidget {
  const Daily3DiaryScreen({Key? key}) : super(key: key);
  @override
  _Daily3DiaryScreenState createState() => _Daily3DiaryScreenState();
}

class _Daily3DiaryScreenState extends State<Daily3DiaryScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  bool _isSaving = false;
  bool _isChecking = true;
  bool _canWrite = false;

  @override
  void initState() {
    super.initState();
    _checkCanWrite();
    ensureDailySessionRecord();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _checkCanWrite() async {
    if (!mounted) return;

    DailySession.resetIfStale();
    if (DailySession.recordId != null) {
      setState(() {
        _canWrite = true;
        _isChecking = false;
      });
      return;
    }

    if (!await shouldShowDailyFlow()) {
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/main', (route) => false);
      return;
    }

    setState(() {
      _canWrite = true;
      _isChecking = false;
    });
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    final messenger = ScaffoldMessenger.of(context);

    if (_titleController.text.trim().isEmpty || _contentController.text.trim().isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('제목과 3줄 일기를 입력해주세요.')));
      return;
    }

    DailySession.resetIfStale();
    final recordId = await ensureDailySessionRecord();
    if (recordId == null) {
      messenger.showSnackBar(const SnackBar(content: Text('오늘 기록을 찾을 수 없습니다.')));
      return;
    }

    setState(() => _isSaving = true);
    final saved = await ApiService().saveDiaryForRecord(
      recordId,
      _titleController.text.trim(),
      _contentController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (saved) {
      messenger.showSnackBar(const SnackBar(content: Text('일기가 저장되었습니다.')));
      await completeDailyFlow(context);
    } else {
      messenger.showSnackBar(const SnackBar(content: Text('일기 저장에 실패했습니다.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking || !_canWrite) {
      return const Scaffold(
        backgroundColor: KiwiColors.background,
        body: Center(child: CircularProgressIndicator(color: KiwiColors.primary)),
      );
    }

    return Scaffold(
      backgroundColor: KiwiColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const KiwiPageTitle(text: '오늘의 이야기를\n기록해주세요'),
              const SizedBox(height: 36),
              const KiwiSectionLabel(text: '제목'),
              const SizedBox(height: 10),
              TextField(
                controller: _titleController,
                autocorrect: false,
                enableSuggestions: false,
                spellCheckConfiguration: const SpellCheckConfiguration.disabled(),
                decoration: kiwiInputDecoration(hint: '제목을 입력해주세요'),
              ),
              const SizedBox(height: 28),
              const KiwiSectionLabel(text: '3줄 일기'),
              const SizedBox(height: 10),
              buildThreeLineDiaryField(controller: _contentController),
              const Spacer(),
              KiwiPrimaryButton(
                label: _isSaving ? '저장 중...' : '기록 완료',
                onPressed: _isSaving ? null : _handleSave,
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}
