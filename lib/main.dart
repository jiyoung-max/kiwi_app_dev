import 'package:flutter/material.dart';

import 'home/HomeScreen.dart';
import 'home/StoreScreen.dart';
import 'login/LoginScreen.dart';
import 'login/SignupScreen.dart'; 
import 'login/AuthLandingScreen.dart'; 

import 'menu/ReportScreen.dart';
import 'menu/CalendarScreen.dart';
import 'menu/Diary/DiaryListScreen.dart';
import 'menu/Diary/DiaryAddScreen.dart'; 
import 'menu/ThinkTool/ThinkToolScreen.dart';
// 1. 새로운 세부 화면 import 추가
import 'menu/ThinkTool/thought_rethinking_screen.dart'; 

import 'nav/MainNavigationScreen.dart'; 

import 'basicprocess/DailyMoodScreen.dart'; 
import 'basicprocess/DailyKeywordScreen.dart'; 
import 'basicprocess/Daily3DiaryScreen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const AuthLandingScreen(), 
      onGenerateRoute: (settings) {
        if (settings.name == '/store') {
          final args = settings.arguments as int? ?? 0;
          return MaterialPageRoute(
            builder: (context) => StoreScreen(currentPoints: args),
          );
        }
        return null;
      },
      routes: {
        '/auth': (context) => const AuthLandingScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/dailyMood': (context) => const DailyMoodScreen(),
        '/dailyKeyword': (context) => const DailyKeywordScreen(),
        '/daily3Diary': (context) => const Daily3DiaryScreen(),
        '/main': (context) => const MainNavigationScreen(),
        '/report': (context) => const ReportScreen(),
        '/calendar': (context) => const CalendarScreen(),
        '/thinkTool': (context) => const ThinkToolScreen(),
        '/diary': (context) => const DiaryListScreen(),
        '/diaryAdd': (context) => const DiaryAddScreen(),
        
        // 2. 세부 화면으로 이동할 수 있는 라우트 경로 등록
        '/thoughtRethink': (context) => const ThoughtRethinkingScreen(),
      },
    );
  }
}