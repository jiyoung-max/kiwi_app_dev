import 'package:flutter/material.dart';
import '../../api/api_service.dart';
import '../../api/think_tool_codes.dart';

class ThoughtRethinkingScreen extends StatefulWidget {
  const ThoughtRethinkingScreen({Key? key}) : super(key: key);

  @override
  _ThoughtRethinkingScreenState createState() => _ThoughtRethinkingScreenState();
}

class _ThoughtRethinkingScreenState extends State<ThoughtRethinkingScreen> {
  final _thoughtController = TextEditingController();
  final _replyController = TextEditingController();

  @override
  void dispose() {
    _thoughtController.dispose();
    _replyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F6),
      appBar: AppBar(
        title: const Text('생각 다시 보기', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "지금 나를 괴롭히는 생각",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: TextField(
                controller: _thoughtController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: "예: 내가 한 실수를 다들 비웃고 있을 거야.",
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.black26),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "그 생각에 반박하거나 다르게 바라보기",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF3467A5)),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: TextField(
                controller: _replyController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: "예: 사람들은 생각보다 타인에게 관심이 없어. 그리고 누구나 실수를 해.",
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.black26),
                ),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final success = await ApiService().saveThinkingToolTextAnswers(
                    toolCode: ThinkToolCodes.rethinkThought,
                    textAnswers: [_thoughtController.text, _replyController.text],
                  );
                  if (!context.mounted) return;
                  messenger.showSnackBar(SnackBar(
                    content: Text(success ? '생각이 저장되었습니다.' : '저장에 실패했습니다.'),
                  ));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3467A5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  "저장하기",
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}