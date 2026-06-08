import 'package:flutter/material.dart';
import '../../api/api_service.dart';
import 'DiaryDetailScreen.dart';
import 'diary_display.dart';
import 'diary_item.dart';
import 'diary_keyword_section.dart';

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
      final dataList = await ApiService().getMyDiaries();
      final now = DateTime.now();
      final monthlyRecords = await ApiService().getMonthlyRecords(now.year, now.month);
      final moodByRecordId = <int, int>{};
      for (final record in monthlyRecords) {
        final id = record['recordId'];
        final score = record['moodScore'];
        if (id != null && score != null) {
          moodByRecordId[int.parse(id.toString())] = int.parse(score.toString());
        }
      }

      final tempDiaries = <DiaryItem>[];
      for (var item in dataList) {
        final recordId = int.tryParse(item['recordId']?.toString() ?? '') ?? 0;
        final rawDate = item['createdAt']?.toString() ?? '';
        final formattedDate = rawDate.length >= 10
            ? rawDate.substring(0, 10).replaceAll('-', '.')
            : '날짜 없음';
        final keywordRecords = await ApiService().getRecordKeywords(recordId);

        tempDiaries.add(DiaryItem(
          diaryId: item['diaryId'] ?? 0,
          recordId: recordId,
          title: item['title'] ?? '제목 없음',
          content: item['content'] ?? '',
          date: formattedDate,
          score: moodByRecordId[recordId] ?? 5,
          keywords: parseKeywordNames(keywordRecords),
        ));
      }

      if (mounted) {
        setState(() {
          _allDiaries = tempDiaries;
          _filteredDiaries = tempDiaries;
          _isLoading = false;
        });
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
              item.date.contains(query) ||
              item.keywords.any((keyword) => keyword.toLowerCase().contains(query.toLowerCase())))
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
                          ? const Center(child: Text("기록된 일기가 없습니다.\n기본 프로세스에서 오늘의 일기를 작성해 보세요!", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 16)))
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              itemCount: _filteredDiaries.length,
                              itemBuilder: (context, index) {
                                final item = _filteredDiaries[index];
                                return GestureDetector(
                                  onTap: () async {
                                    final navigator = Navigator.of(context);
                                    final changed = await navigator.push<bool>(
                                      MaterialPageRoute(
                                        builder: (_) => DiaryDetailScreen(item: item),
                                      ),
                                    );
                                    if (!mounted) return;
                                    if (changed == true) {
                                      _fetchServerDiaries();
                                    }
                                  },
                                  child: Container(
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
                                      if (item.keywords.isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        buildDiaryKeywordChips(item.keywords),
                                      ],
                                      const SizedBox(height: 8),
                                      buildMoodScoreReadOnly(item.score, compact: true),
                                      if (item.content.isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          item.content,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(color: Colors.black87.withValues(alpha: 0.7), fontSize: 14, height: 1.4),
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
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    if (_isSearchBarVisible) {
                      _isSearchBarVisible = false;
                      _searchController.clear();
                      _filteredDiaries = _allDiaries;
                    } else {
                      _isSearchBarVisible = true;
                    }
                  });
                },
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Color(0xFF3467A5),
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
                  ),
                  child: Icon(
                    _isSearchBarVisible ? Icons.close : Icons.search,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}