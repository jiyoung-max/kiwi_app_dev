import 'package:flutter/material.dart';

class DailyKeywordScreen extends StatefulWidget {
  const DailyKeywordScreen({Key? key}) : super(key: key);
  @override
  _DailyKeywordScreenState createState() => _DailyKeywordScreenState();
}

class _DailyKeywordScreenState extends State<DailyKeywordScreen> {
  List<String> keywords = ["즐거운", "행복한", "활기찬", "이상한", "우울한", "심심한", "피곤한", "화나는", "슬픈"];
  Set<String> selectedKeywords = {};

  void _showAddDialog() {
    TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("키워드 추가"),
        content: TextField(controller: controller, decoration: const InputDecoration(hintText: "새로운 키워드를 입력하세요")),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("취소")),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                setState(() => keywords.add(controller.text));
                Navigator.pop(context);
              }
            },
            child: const Text("추가"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 80),
              const Text("오늘을 설명하는 키워드", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
              const SizedBox(height: 40),
              Expanded(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 12, runSpacing: 16, alignment: WrapAlignment.center,
                    children: [
                      ...keywords.map((k) {
                        final isS = selectedKeywords.contains(k);
                        return GestureDetector(
                          onTap: () => setState(() => isS ? selectedKeywords.remove(k) : selectedKeywords.add(k)),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            decoration: BoxDecoration(color: isS ? const Color(0xFF90CAF9) : Colors.white, borderRadius: BorderRadius.circular(30), border: Border.all(color: isS ? const Color(0xFF90CAF9) : Colors.grey.shade300)),
                            child: Text("#$k", style: TextStyle(fontSize: 16, color: isS ? Colors.white : Colors.black87)),
                          ),
                        );
                      }).toList(),
                      GestureDetector(
                        onTap: _showAddDialog,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.grey.shade300)),
                          child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.add, size: 18, color: Colors.grey), SizedBox(width: 4), Text("추가", style: TextStyle(color: Colors.grey))]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/daily3Diary'),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3467A5), minimumSize: const Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                child: const Text("선택 완료", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}