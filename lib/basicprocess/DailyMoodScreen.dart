import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../api/daily_session.dart';
import '../home/kiwi_appearance.dart';
import '../home/store_item_assets.dart';
import '../theme/kiwi_theme.dart';
import 'daily_flow_actions.dart';

class DailyMoodScreen extends StatefulWidget {
  const DailyMoodScreen({Key? key}) : super(key: key);
  @override
  _DailyMoodScreenState createState() => _DailyMoodScreenState();
}

class _DailyMoodScreenState extends State<DailyMoodScreen> {
  double _currentScore = 5.0;
  bool _isSaving = false;
  String _kiwiImage = StoreItemAssets.baseKiwi;
  Color _backgroundColor = StoreItemAssets.backgrounds.first.color;

  @override
  void initState() {
    super.initState();
    DailySession.reset();
    _loadKiwiImage();
  }

  Future<void> _loadKiwiImage() async {
    final appearance = await loadKiwiAppearance();
    if (!mounted) return;
    setState(() {
      _kiwiImage = appearance.kiwiImage;
      _backgroundColor = appearance.backgroundColor;
    });
  }

  Future<int?> _saveMoodRecord(int moodScore) async {
    var recordId = await ApiService().ensureTodayRecord(moodScore);
    if (recordId != null) return recordId;

    final refreshed = await ApiService().refreshToken();
    if (refreshed) {
      recordId = await ApiService().ensureTodayRecord(moodScore);
    }
    return recordId;
  }

  Future<void> _handleNext() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final moodScore = _currentScore.toInt();

    DailySession.moodScore = moodScore;
    final recordId = await _saveMoodRecord(moodScore);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (recordId != null) {
      DailySession.recordId = recordId;
      navigator.pushNamed('/dailyKeyword');
      return;
    }

    messenger.showSnackBar(
      const SnackBar(content: Text('감정 기록 저장에 실패했습니다. 다시 로그인 후 시도해 주세요.')),
    );
  }

  void _closeFlow() {
    skipDailyFlow(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close, size: 26),
          onPressed: _closeFlow,
        ),
        actions: [buildDailySkipButton(context)],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 12),
              const KiwiPageTitle(text: '오늘의 감정 점수는\n몇점인가요?'),
              const Spacer(),
              Image.asset(_kiwiImage, height: 200),
              const Spacer(),
              Text(
                '${_currentScore.toInt()}',
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w800,
                  color: KiwiColors.primary,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 8),
              Slider(
                value: _currentScore,
                min: 1,
                max: 10,
                divisions: 9,
                onChanged: _isSaving ? null : (v) => setState(() => _currentScore = v),
              ),
              const SizedBox(height: 24),
              KiwiPrimaryButton(
                label: _isSaving ? '저장 중...' : '선택 완료',
                onPressed: _isSaving ? null : _handleNext,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
