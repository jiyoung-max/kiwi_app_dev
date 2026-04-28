import 'package:flutter/material.dart';

class DiaryItem {
  final String title;
  final String date;
  final int score;

  DiaryItem({required this.title, required this.date, required this.score});

  factory DiaryItem.fromJson(Map<String, dynamic> json) {
    return DiaryItem(
      title: json['title'],
      date: json['date'],
      score: json['score'],
    );
  }
}

class DiaryListScreen extends StatefulWidget {
  const DiaryListScreen({Key? key}) : super(key: key);

  @override
  _DiaryListScreenState createState() => _DiaryListScreenState();
}

class _DiaryListScreenState extends State<DiaryListScreen> {
  final List<DiaryItem> _diaries = [
    DiaryItem(title: "오늘의 일기", date: "2026.04.28", score: 5),
    DiaryItem(title: "어제는 힘들었다", date: "2026.04.27", score: 2),
    DiaryItem(title: "맛있는 거 먹음", date: "2026.04.26", score: 4),
  ];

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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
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
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _diaries.length,
                    itemBuilder: (context, index) {
                      final item = _diaries[index];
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
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  item.date,
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                Icon(
                                  _getEmotionIcon(item.score),
                                  color: const Color(0xFF3467A5),
                                  size: 28,
                                ),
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
                offset: const Offset(0, -165),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                icon: Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Color(0xFF3467A5),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
                    ],
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 30),
                ),
                onSelected: (String value) {
                  switch (value) {
                    case 'search':
                      break;
                    case 'add':
                      break;
                    case 'edit':
                      break;
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(
                    value: 'search',
                    child: Row(
                      children: [
                        Icon(Icons.search, color: Colors.black54),
                        SizedBox(width: 10),
                        Text('일기 검색'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'add',
                    child: Row(
                      children: [
                        Icon(Icons.post_add, color: Colors.black54),
                        SizedBox(width: 10),
                        Text('일기 추가'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, color: Colors.black54),
                        SizedBox(width: 10),
                        Text('일기 수정'),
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