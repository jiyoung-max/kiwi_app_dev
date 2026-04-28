import 'package:flutter/material.dart';

import 'home/HomeScreen.dart';
import 'home/StoreScreen.dart';
import 'login/LoginScreen.dart';
import 'menu/ReportScreen.dart';
import 'menu/DiaryListScreen.dart';
import 'nav/MainNavigationScreen.dart'; 

import 'basicprocess/DailyMoodScreen.dart'; 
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
      
     
      home: const LoginScreen(), 
      
      routes: {
        '/login': (context) => const LoginScreen(),
        
        '/dailyMood': (context) => const DailyMoodScreen(),
        '/daily3Diary': (context) => const Daily3DiaryScreen(),
       
        '/main': (context) => const MainNavigationScreen(),
        
        '/report': (context) => const ReportScreen(),
        '/diary': (context) => const DiaryListScreen(),
        '/store': (context) => const StoreScreen(),
      },
    );
  }
}