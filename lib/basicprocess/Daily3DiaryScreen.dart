import 'package:flutter/material.dart';

class Daily3DiaryScreen extends StatefulWidget {
  const Daily3DiaryScreen({Key? key}) : super(key: key);
  @override
  _Daily3DiaryScreenState createState() => _Daily3DiaryScreenState();
}

class _Daily3DiaryScreenState extends State<Daily3DiaryScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
              const SizedBox(height: 30),
              const Text("오늘의 이야기를\n기록해주세요", textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50), height: 1.5)),
              const SizedBox(height: 40),
              Container(decoration: BoxDecoration(color: const Color(0xFFF2F4F6), borderRadius: BorderRadius.circular(15)), child: TextField(controller: _titleController, decoration: const InputDecoration(contentPadding: EdgeInsets.all(20), border: InputBorder.none, hintText: "제목을 입력해주세요"))),
              const SizedBox(height: 20),
              Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF3467A5), width: 1.5)), child: TextField(controller: _contentController, maxLines: 8, decoration: const InputDecoration(contentPadding: EdgeInsets.all(20), border: InputBorder.none, hintText: "오늘 기억에 남는 일을 3줄로 써주세요..."))),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/main', (route) => false),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3467A5), minimumSize: const Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                child: const Text("기록 완료", style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}