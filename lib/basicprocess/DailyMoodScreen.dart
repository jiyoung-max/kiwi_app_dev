import 'dart:async';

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
  String _kiwiImage = StoreItemAssets.baseKiwi;
  Color _backgroundColor = StoreItemAssets.backgrounds.first.color;

  @override
  void initState() {
    super.initState();
    DailySession.resetIfStale();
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

  Future<void> _persistMoodToServer(int moodScore) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      final recordId = await ApiService().ensureTodayRecord(moodScore);
      if (recordId != null) {
        DailySession.bindRecord(recordId);
        return;
      }
      if (attempt == 0 && await ApiService().refreshToken()) continue;
      break;
    }
  }

  Future<void> _handleNext() async {
    final navigator = Navigator.of(context);
    final moodScore = _currentScore.toInt();

    DailySession.bindMoodOnly(moodScore);
    navigator.pushNamed('/dailyKeyword');

    unawaited(_persistMoodToServer(moodScore));
  }

  void _closeFlow() {
    exitDailyFlowToMain(context);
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
                onChanged: (v) => setState(() => _currentScore = v),
              ),
              const SizedBox(height: 24),
              KiwiPrimaryButton(
                label: '선택 완료',
                onPressed: _handleNext,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
