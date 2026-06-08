import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../basicprocess/daily_flow_actions.dart';
import '../utils/local_date.dart';

import '../home/HomeScreen.dart';
import '../menu/Diary/DiaryListScreen.dart';
import '../menu/ReportScreen.dart';
import '../menu/CalendarScreen.dart';
import '../menu/ThinkTool/ThinkToolScreen.dart';
import '../theme/kiwi_theme.dart'; 

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> with WidgetsBindingObserver {
  int _selectedIndex = 2;
  int _userPoints = 0;
  String _trackedDate = localToday();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadUserInfo();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureDailyFlowOnEnter());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkDailyFlowForNewDay();
    }
  }

  Future<void> _ensureDailyFlowOnEnter() async {
    _trackedDate = localToday();
    if (!mounted) return;
    await maybeStartDailyFlow(context);
  }

  Future<void> _checkDailyFlowForNewDay() async {
    final today = localToday();
    if (_trackedDate == today) return;
    _trackedDate = today;

    if (!mounted) return;
    await maybeStartDailyFlow(context);
  }

  Future<void> _loadUserInfo() async {
    final user = await ApiService().getMyInfo();
    if (!mounted || user == null) return;
    setState(() {
      _userPoints = user['kiwiBalance'] ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          const DiaryListScreen(),
          const ThinkToolScreen(),
          HomeScreen(
            points: _userPoints,
            onPageEntered: _loadUserInfo,
          ),
          const CalendarScreen(),
          const ReportScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        height: 100,
        padding: const EdgeInsets.only(bottom: 10),
        decoration: const BoxDecoration(
          color: KiwiColors.background,
          border: Border(top: BorderSide(color: KiwiColors.border, width: 1)),
        ),
        child: Row(
          children: [
            _buildBottomItem(Icons.edit_note, "일기기록", 0),
            _buildBottomItem(Icons.psychology, "생각 정리 도구", 1),
            _buildBottomCenterItem(Icons.favorite, "오늘의 감정", 2),
            _buildBottomItem(Icons.calendar_month, "캘린더", 3),
            _buildBottomItem(Icons.bar_chart, "리포트", 4),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomItem(IconData icon, String label, int index) {
    bool isSelected = _selectedIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedIndex = index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? KiwiColors.primary : KiwiColors.textHint, size: 24),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 11, color: isSelected ? KiwiColors.primary : KiwiColors.textHint)),
          ],
        ),
      ),
    );
  }

  Future<void> _onCenterTabTap() async {
    if (await shouldShowDailyFlow()) {
      if (!mounted) return;
      await startDailyFlow(context);
      return;
    }
    setState(() => _selectedIndex = 2);
  }

  Widget _buildBottomCenterItem(IconData icon, String label, int index) {
    bool isSelected = _selectedIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: _onCenterTabTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: isSelected ? const BoxDecoration(color: KiwiColors.primary, shape: BoxShape.circle) : null,
              child: Icon(icon, color: isSelected ? Colors.white : KiwiColors.textHint, size: 30),
            ),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 11, color: isSelected ? KiwiColors.primary : KiwiColors.textHint, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}