import 'package:flutter/material.dart';

import '../home/HomeScreen.dart';
import '../menu/Diary/DiaryListScreen.dart';
import '../menu/ReportScreen.dart';
import '../menu/CalendarScreen.dart';
import '../menu/ThinkTool/ThinkToolScreen.dart'; 

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 2;
  int _userPoints = 100;

  void _addPoints(int amount) {
    if (!mounted) return;
    setState(() {
      _userPoints += amount;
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
            onPageEntered: () => _addPoints(20),
          ),
          const CalendarScreen(),
          const ReportScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        height: 100,
        padding: const EdgeInsets.only(bottom: 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.black12, width: 0.5)),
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
            Icon(icon, color: isSelected ? const Color(0xFF3467A5) : Colors.grey, size: 24),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 11, color: isSelected ? const Color(0xFF3467A5) : Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomCenterItem(IconData icon, String label, int index) {
    bool isSelected = _selectedIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedIndex = index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: isSelected ? const BoxDecoration(color: Color(0xFF3467A5), shape: BoxShape.circle) : null,
              child: Icon(icon, color: isSelected ? Colors.white : Colors.grey, size: 30),
            ),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 11, color: isSelected ? const Color(0xFF3467A5) : Colors.grey, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}