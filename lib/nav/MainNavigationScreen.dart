import 'package:flutter/material.dart';

import '../home/HomeScreen.dart';
import '../menu/DiaryListScreen.dart';
import '../menu/ReportScreen.dart';
import '../menu/CalendarScreen.dart';
import '../menu/ThinkToolScreen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 2; 

  final List<Widget> _screens = [
    const DiaryListScreen(),
    const ThinkToolScreen(), 
    const HomeScreen(),
    const CalendarScreen(),
    const ReportScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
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
            _buildBottomItem(Icons.favorite_border, "오늘의 감정", 2, iconSize: 30),
            _buildBottomItem(Icons.calendar_month, "캘린더", 3),
            _buildBottomItem(Icons.bar_chart, "리포트", 4),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomItem(IconData icon, String label, int index, {double iconSize = 24}) {
    bool isSelected = _selectedIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });
        },
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF3467A5) : Colors.grey,
              size: iconSize,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isSelected ? const Color(0xFF3467A5) : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}