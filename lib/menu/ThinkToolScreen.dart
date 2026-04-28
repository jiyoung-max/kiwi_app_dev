import 'package:flutter/material.dart';

class ThinkToolScreen extends StatefulWidget {
  const ThinkToolScreen({Key? key}) : super(key: key);

  @override
  _ThinkToolScreenState createState() => _ThinkToolScreenState();
}

class _ThinkToolScreenState extends State<ThinkToolScreen> {
  final List<Map<String, dynamic>> _tools = [
    {"title": "생각 다시 보기", "icon": Icons.refresh_rounded, "route": "/rethink"},
    {"title": "다른 시선에서 바라보기", "icon": Icons.remove_red_eye_outlined, "route": "/perspective"},
    {"title": "느낌과 사실 나누기", "icon": Icons.library_books_outlined, "route": "/fact_check"},
    {"title": "최악의 생각 살펴보기", "icon": Icons.warning_amber_rounded, "route": "/worst_case"},
    {"title": "마음 쉬어가기", "icon": Icons.self_improvement_rounded, "route": "/rest"},
    {"title": "호흡하고 안정 찾기", "icon": Icons.air_rounded, "route": "/breathing"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const Icon(Icons.psychology, color: Color(0xFF3467A5), size: 32),
                  const SizedBox(width: 8),
                  const Text(
                    "생각 정리 도구",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3467A5),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.9,
                ),
                itemCount: _tools.length,
                itemBuilder: (context, index) {
                  final tool = _tools[index];
                  return GestureDetector(
                    onTap: () {
                      // 나중에 각 화면 파일을 만들고 Navigator로 연결하세요
                      // Navigator.pushNamed(context, tool['route']);
                      print("${tool['title']} 클릭됨");
                    },
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F4F6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            tool['icon'],
                            color: const Color(0xFF3467A5),
                            size: 40,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            tool['title'],
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}