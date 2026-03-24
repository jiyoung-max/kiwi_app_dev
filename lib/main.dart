import 'package:flutter/material.dart';
import 'home_screen.dart'; // 1. 우리가 만든 홈 화면 파일을 불러와요!

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // 오른쪽 상단 'Debug' 띠를 없애줘요
      home: const HomeScreen(), // 2. 앱이 켜지자마자 HomeScreen을 보여줘!
    );
  }
}