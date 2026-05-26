import 'package:flutter/material.dart';
import 'package:kiwi_app/api/api_service.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class DiaryItem {
  final int diaryId;
  final String title;
  final String content;
  final String date;
  final int score;

  DiaryItem({
    required this.diaryId,
    required this.title,
    required this.content,
    required this.date,
    required this.score,
  });
}

class DiaryListScreen extends StatefulWidget {
  const DiaryListScreen({Key? key}) : super(key: key);

  @override
  _DiaryListScreenState createState() => _DiaryListScreenState();
}

class _DiaryListScreenState extends State<DiaryListScreen> {
  List<DiaryItem> _allDiaries = [];
  List<DiaryItem> _filteredDiaries = [];
  bool _isLoading = true;

  final TextEditingController _searchController = TextEditingController();
  bool _isSearchBarVisible = false;

  @override
  void initState() {
    super.initState();
    _fetchServerDiaries();
  }

  Future<void> _fetchServerDiaries() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    
    try {
      final Map<String, String> headers = ApiService().getHeadersForExternal();

      final response = await http.get(
        Uri.parse("${ApiService.baseUrl}/api/diaries"),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> decoded = jsonDecode(response.body);
        final List<dynamic> dataList = decoded['data'] ?? [];
        
        List<DiaryItem> tempDiaries = [];
        for (var item in dataList) {
          String rawDate = item['createdAt']?.toString() ?? '';
          String formattedDate = rawDate.length >= 10 
              ? rawDate.substring(0, 10).replaceAll('-', '.') 
              : '날짜 없음';

          tempDiaries.add(DiaryItem(
            diaryId: item['diaryId'] ?? 0,
            title: item['title'] ?? '제목 없음',
            content: item['content'] ?? '',
            date: formattedDate,
            score: item['moodScore'] ?? 5, 
          ));
        }

        if (mounted) {
          setState(() {
            _allDiaries = tempDiaries;
            _filteredDiaries = tempDiaries;
            _isLoading = false;
          });
        }
      } else if (response.statusCode == 401) {
        bool isRefreshed = await ApiService().refreshToken();
        if (isRefreshed) {
          _fetchServerDiaries();
        } else {
          if (mounted) setState(() => _isLoading = false);
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      print("일기 리스트 로딩 중 통신 에러: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _filterDiaries(String query) {
    setState(() {
      _filteredDiaries = _allDiaries
          .where((item) =>
              item.title.toLowerCase().contains(query.toLowerCase()) ||
              item.content.toLowerCase().contains(query.toLowerCase()) ||
              item.date.contains(query))
          .toList();
    });
  }

  IconData _getEmotionIcon(int score) {
    if (score >= 8) return Icons.sentiment_very_satisfied;
    if (score >= 6) return Icons.sentiment_satisfied;
    if (score >= 4) return Icons.sentiment_neutral;
    if (score >= 2) return Icons.sentiment_dissatisfied;
    return Icons.sentiment_very_dissatisfied;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.edit_note, color: Color(0xFF3467A5), size: 32),
                          const SizedBox(width: 8),
                          const Text(
                            "일기 기록",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF3467A5),
                            ),
                          ),
                          const Spacer(),
                          // ★ 완벽 고정: 내부 로딩 조건문 결합을 완전히 해제하여 
                          // 어떤 순간에도 무조건 순수한 refresh 화살표 아이콘만 렌더링되게 만들었습니다.
                          IconButton(
                            key: const ValueKey('static_refresh_btn'),
                            icon: const Icon(Icons.refresh, color: Color(0xFF3467A5), size: 28),
                            onPressed: _fetchServerDiaries,
                          )
                        ],
                      ),
                      if (_isSearchBarVisible) ...[
                        const SizedBox(height: 15),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F4F6),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: _filterDiaries,
                            decoration: InputDecoration(
                              hintText: "제목, 내용 또는 날짜 검색",
                              border: InputBorder.none,
                              prefixIcon: const Icon(Icons.search, size: 20),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.close, size: 20),
                                onPressed: () {
                                  setState(() {
                                    _isSearchBarVisible = false;
                                    _searchController.clear();
                                    _filteredDiaries = _allDiaries;
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: _isLoading
                      ? const SizedBox.shrink() // 데이터 로딩 영역은 로딩바 없이 깔끔하게 비워둡니다.
                      : _filteredDiaries.isEmpty
                          ? const Center(child: Text("기록된 일기가 없습니다.\n오늘의 첫 일기를 남겨보세요!", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 16)))
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              itemCount: _filteredDiaries.length,
                              itemBuilder: (context, index) {
                                final item = _filteredDiaries[index];
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF2F4F6),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                      ),
                                      if (item.content.isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          item.content,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(color: Colors.black87.withOpacity(0.7), fontSize: 14),
                                        ),
                                      ],
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(item.date, style: const TextStyle(color: Colors.grey)),
                                          Icon(_getEmotionIcon(item.score), color: const Color(0xFF3467A5), size: 28),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
            Positioned(
              bottom: 20,
              right: 20,
              child: PopupMenuButton<String>(
                offset: const Offset(0, -115),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                icon: Container(
                  width: 56, height: 56,
                  decoration: const BoxDecoration(
                    color: Color(0xFF3467A5),
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 30),
                ),
                onSelected: (value) async {
                  if (value == 'search') {
                    setState(() => _isSearchBarVisible = true);
                  } else if (value == 'add') {
                    final bool? isAdded = await Navigator.pushNamed(context, '/diaryAdd') as bool?;
                    if (isAdded == true) {
                      print("일기 추가 완료 신호 감지! 서버에서 목록을 갱신합니다.");
                      _fetchServerDiaries(); 
                    }
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'search',
                    child: Row(
                      children: [
                        Icon(Icons.search, color: Colors.black54),
                        SizedBox(width: 10),
                        Text('일기 검색'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'add',
                    child: Row(
                      children: [
                        Icon(Icons.post_add, color: Colors.black54),
                        SizedBox(width: 10),
                        Text('일기 추가'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}