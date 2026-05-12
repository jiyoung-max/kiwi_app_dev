import 'package:flutter/material.dart';
import 'package:kiwi_app/api/api_service.dart';

class DiaryAddScreen extends StatefulWidget {
  const DiaryAddScreen({Key? key}) : super(key: key);
  @override
  _DiaryAddScreenState createState() => _DiaryAddScreenState();
}

class _DiaryAddScreenState extends State<DiaryAddScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  double _currentScore = 5.0;
  List<String> keywords = ["즐거운", "행복한", "활기찬", "이상한", "우울한", "심심한", "피곤한", "화나는", "슬픈"];
  Set<String> selectedKeywords = {};

  Future<void> _handleSave() async {
    if (_titleController.text.isEmpty || _contentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("제목과 내용을 입력해주세요.")));
      return;
    }

    final String today = DateTime.now().toString().substring(0, 10);
    int? recordId = await ApiService().createRecord(today, _currentScore.toInt());

    if (recordId != null) {
      String keywordsText = selectedKeywords.map((k) => "#$k").join(" ");
      String finalContent = "$keywordsText\n\n${_contentController.text}";

      bool success = await ApiService().saveDiary(recordId, _titleController.text, finalContent);
      if (success && mounted) {
        Navigator.pop(context, true);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("저장 실패 (로그인 상태를 확인하세요)")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close, color: Colors.black), onPressed: () => Navigator.pop(context)),
        title: const Text("일기", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("제목:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                TextField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    hintText: "제목을 입력하세요",
                    filled: true,
                    fillColor: const Color(0xFFF2F4F6),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  children: [
                    const Text("감정 점수:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 10),
                    Container(
                      width: 40, height: 35,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(10)),
                      child: Text("${_currentScore.toInt()}"),
                    ),
                    Expanded(
                      child: Slider(
                        value: _currentScore,
                        min: 1, max: 10,
                        divisions: 9,
                        activeColor: const Color(0xFF3467A5),
                        onChanged: (v) => setState(() => _currentScore = v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                const Text("키워드:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10, runSpacing: 10,
                  children: keywords.map((k) {
                    final isS = selectedKeywords.contains(k);
                    return GestureDetector(
                      onTap: () => setState(() => isS ? selectedKeywords.remove(k) : selectedKeywords.add(k)),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isS ? const Color(0xFF90CAF9) : const Color(0xFFF2F4F6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text("#$k", style: TextStyle(color: isS ? Colors.white : Colors.black87)),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 30),
                const Text("3줄 일기:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(color: const Color(0xFFF2F4F6), borderRadius: BorderRadius.circular(20)),
                  child: TextField(
                    controller: _contentController,
                    maxLines: 8,
                    decoration: const InputDecoration(hintText: "이야기를 들려주세요...", contentPadding: EdgeInsets.all(15), border: InputBorder.none),
                  ),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: _handleSave,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3467A5), minimumSize: const Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                  child: const Text("기록 완료", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}