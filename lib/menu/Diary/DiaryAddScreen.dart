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
    int? recordId;
    
    // 1. 기록 생성 요청
    Map<String, dynamic> result = await ApiService().createRecord(today, _currentScore.toInt());

    if (result['success']) {
      recordId = result['recordId'];
    } 
    // 2. 401 에러(토큰 만료) 시 자동 재발급 후 다시 시도
    else if (result['code'] == 401) {
      bool isRefreshed = await ApiService().refreshToken();
      if (isRefreshed) {
        result = await ApiService().createRecord(today, _currentScore.toInt());
        if (result['success']) recordId = result['recordId'];
      }
    }
    
    // 3. 만약 409 에러(이미 오늘 기록 존재)이거나 생성에 실패했는데 메시지가 존재한다고 뜰 때
    if (recordId == null && (result['code'] == 409 || (result['message'] != null && result['message'].contains("이미 존재")))) {
      print("오늘 기록이 중복되므로 안전하게 기존 recordId를 서버에서 땡겨옵니다.");
      recordId = await ApiService().getRecordByDate(today);
    }

    // 4. recordId를 최종 확보했다면 이제 안심하고 일기 생성 진행!
    if (recordId != null) {
      String keywordsText = selectedKeywords.map((k) => "#$k").join(" ");
      String finalContent = "$keywordsText\n\n${_contentController.text}";

      int? diaryId = await ApiService().createDiary(recordId, _titleController.text, finalContent);
      
      if (diaryId != null && mounted) {
        print("중복 우회 처리 후 일기 작성 최종 대성공!");
        Navigator.pop(context, true); 
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("일기 생성 실패: 내용을 확인해주세요.")));
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("기록을 동사화하지 못했습니다. 디버그 콘솔 로그를 확인해 주세요.")));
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
        // 왼쪽 닫기 버튼 크기 및 패딩 안정화
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black, size: 26), 
          onPressed: () => Navigator.pop(context)
        ),
        title: const Text(
          "일기", 
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 20)
        ),
        centerTitle: true,
        // ★ 중요: 우측 상단 영역에 어떤 로딩 바나 컴포넌트도 침범하지 못하도록 강제 빈 배열 처리
        actions: const [
          SizedBox(width: 48), // 좌측 leading 버튼(48px)과 대칭을 맞추어 타이틀을 완벽하게 가운데 정렬
        ],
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