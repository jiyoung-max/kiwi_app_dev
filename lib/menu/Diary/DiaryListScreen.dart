import 'package:flutter/material.dart';

class DiaryItem {
  final String title;
  final String date;
  final int score;

  DiaryItem({required this.title, required this.date, required this.score});
}

class DiaryListScreen extends StatefulWidget {
  const DiaryListScreen({Key? key}) : super(key: key);

  @override
  _DiaryListScreenState createState() => _DiaryListScreenState();
}

class _DiaryListScreenState extends State<DiaryListScreen> {
  final List<DiaryItem> _allDiaries = [
    DiaryItem(title: "제주도 여행 1일차 ✈️", date: "2026.05.10", score: 5),
    DiaryItem(title: "졸업 프로젝트 마감 임박...", date: "2026.05.09", score: 2),
    DiaryItem(title: "성수동 카페 투어 성공적", date: "2026.05.08", score: 4),
  ];

  List<DiaryItem> _filteredDiaries = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchBarVisible = false;

  @override
  void initState() {
    super.initState();
    _filteredDiaries = _allDiaries;
  }

  void _filterDiaries(String query) {
    setState(() {
      _filteredDiaries = _allDiaries
          .where((item) =>
              item.title.toLowerCase().contains(query.toLowerCase()) ||
              item.date.contains(query))
          .toList();
    });
  }

  IconData _getEmotionIcon(int score) {
    if (score >= 5) return Icons.sentiment_very_satisfied;
    if (score >= 4) return Icons.sentiment_satisfied;
    if (score >= 3) return Icons.sentiment_neutral;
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
                              hintText: "제목 또는 날짜 검색",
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
                  child: ListView.builder(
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
                onSelected: (value) {
                  if (value == 'search') {
                    setState(() => _isSearchBarVisible = true);
                  } else if (value == 'add') {
                    Navigator.pushNamed(context, '/diaryAdd');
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