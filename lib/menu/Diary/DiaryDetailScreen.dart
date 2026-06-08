import 'package:flutter/material.dart';
import '../../api/api_service.dart';
import 'DiaryAddScreen.dart';
import 'diary_display.dart';
import 'diary_item.dart';
import 'diary_keyword_section.dart';

class DiaryDetailScreen extends StatefulWidget {
  final DiaryItem item;

  const DiaryDetailScreen({super.key, required this.item});

  @override
  State<DiaryDetailScreen> createState() => _DiaryDetailScreenState();
}

class _DiaryDetailScreenState extends State<DiaryDetailScreen> {
  late DiaryItem _item;
  bool _isLoading = false;
  bool _wasUpdated = false;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
    _refreshDiary();
  }

  Future<void> _refreshDiary() async {
    setState(() => _isLoading = true);
    final data = await ApiService().getDiaryByRecord(_item.recordId);
    if (!mounted) return;

    if (data != null) {
      final rawDate = data['createdAt']?.toString() ?? '';
      final formattedDate = rawDate.length >= 10
          ? rawDate.substring(0, 10).replaceAll('-', '.')
          : _item.date;
      final keywordRecords = await ApiService().getRecordKeywords(_item.recordId);
      final record = await ApiService().getRecordDetail(_item.recordId);
      final moodScore = int.tryParse(record?['moodScore']?.toString() ?? '') ?? _item.score;

      setState(() {
        _item = DiaryItem(
          diaryId: data['diaryId'] ?? _item.diaryId,
          recordId: data['recordId'] ?? _item.recordId,
          title: data['title'] ?? _item.title,
          content: data['content'] ?? _item.content,
          date: formattedDate,
          score: moodScore,
          keywords: parseKeywordNames(keywordRecords),
        );
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleDelete() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('일기 삭제'),
        content: const Text('이 일기를 삭제할까요?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('취소')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('삭제', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isLoading = true);
    final success = await ApiService().deleteDiary(_item.recordId);
    if (!mounted) return;

    if (success) {
      navigator.pop(true);
    } else {
      setState(() => _isLoading = false);
      messenger.showSnackBar(const SnackBar(content: Text('일기 삭제에 실패했습니다.')));
    }
  }

  Future<void> _handleEdit() async {
    final navigator = Navigator.of(context);
    final updated = await navigator.push<bool>(
      MaterialPageRoute(
        builder: (_) => DiaryAddScreen(
          recordId: _item.recordId,
          initialTitle: _item.title,
          initialContent: _item.content,
          initialKeywords: _item.keywords,
          moodScore: _item.score,
        ),
      ),
    );

    if (!mounted) return;
    if (updated == true) {
      _wasUpdated = true;
      await _refreshDiary();
    }
  }

  void _popWithResult() {
    Navigator.pop(context, _wasUpdated);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _popWithResult();
      },
      child: Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: _popWithResult,
        ),
        title: const Text('일기 상세', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Color(0xFF3467A5)),
            onPressed: _isLoading ? null : _handleEdit,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: _isLoading ? null : _handleDelete,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF3467A5)))
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _item.title,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Text(_item.date, style: const TextStyle(color: Colors.grey, fontSize: 14)),
                      const SizedBox(height: 24),
                      const Text("키워드", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      buildDiaryKeywordChips(_item.keywords),
                      const SizedBox(height: 24),
                      const Text('기분 스코어', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      buildMoodScoreReadOnly(_item.score),
                      const SizedBox(height: 24),
                      const Text('3줄 일기', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text(
                        _item.content,
                        style: const TextStyle(fontSize: 16, height: 1.6),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    ),
    );
  }
}
