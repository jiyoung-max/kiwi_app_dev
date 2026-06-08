import 'package:flutter/material.dart';
import '../api/api_service.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({Key? key}) : super(key: key);

  @override
  _ReportScreenState createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  int recordCount = 0;
  String topEmotion = "-";
  String nickname = "나";
  List<Map<String, dynamic>> _alerts = [];
  bool _isLoading = true;
  bool _isSearching = false;
  Map<String, dynamic>? _searchResult;
  String? _searchedDateLabel;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    setState(() => _isLoading = true);
    final now = DateTime.now();
    final from = DateTime(now.year, now.month, 1).toIso8601String().substring(0, 10);
    final to = now.toIso8601String().substring(0, 10);

    final user = await ApiService().getMyInfo();
    final dashboard = await ApiService().getReportDashboard(from, to);
    final emotion = await ApiService().getEmotionTrend(from, to);
    final alerts = await ApiService().getReportAlerts();

    if (!mounted) return;
    setState(() {
      nickname = user?['nickname']?.toString() ?? '나';
      recordCount = dashboard?['recordCount'] ?? 0;
      final keywords = dashboard?['topKeywords'] as List?;
      topEmotion = (keywords != null && keywords.isNotEmpty)
          ? keywords.first['keyword']?.toString() ?? '-'
          : (emotion?['averageEmotionScore']?.toString() ?? '-');
      _alerts = alerts;
      _isLoading = false;
    });
  }

  Future<void> _searchByDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null || !mounted) return;

    setState(() {
      _isSearching = true;
      _searchResult = null;
      _searchedDateLabel = '${picked.year}.${picked.month.toString().padLeft(2, '0')}.${picked.day.toString().padLeft(2, '0')}';
    });

    final dateStr = picked.toIso8601String().substring(0, 10);
    final record = await ApiService().getRecordByDateDetail(dateStr);
    Map<String, dynamic>? diary;
    if (record?['recordId'] != null) {
      diary = await ApiService().getDiaryByRecord(int.parse(record!['recordId'].toString()));
    }

    if (!mounted) return;
    setState(() {
      _isSearching = false;
      _searchResult = {
        'record': record,
        'diary': diary,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF3467A5)))
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        const Icon(Icons.bar_chart, color: Color(0xFF3467A5), size: 36),
                        const SizedBox(width: 10),
                        const Text("리포트", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF3467A5))),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.search, color: Color(0xFF3467A5)),
                          onPressed: _searchByDate,
                        ),
                      ],
                    ),
                  ),
                  if (_searchedDateLabel != null) _buildSearchResultCard(),
                  _buildMonthlySummaryCard(),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    child: Row(children: [Text("리포트 알림", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))]),
                  ),
                  Expanded(
                    child: _alerts.isEmpty
                        ? const Center(child: Text("알림이 없습니다.", style: TextStyle(color: Colors.grey)))
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: _alerts.length,
                            itemBuilder: (context, index) => _buildAlertItem(_alerts[index]),
                          ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildSearchResultCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: _isSearching
          ? const Row(
              children: [
                SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF3467A5))),
                SizedBox(width: 12),
                Text('기록을 찾는 중...'),
              ],
            )
          : _searchResult == null || _searchResult!['record'] == null
              ? Text('$_searchedDateLabel 에 기록이 없습니다.', style: const TextStyle(color: Colors.grey))
              : _buildRecordDetail(_searchResult!),
    );
  }

  Widget _buildRecordDetail(Map<String, dynamic> result) {
    final record = result['record'] as Map<String, dynamic>;
    final diary = result['diary'] as Map<String, dynamic>?;
    final mood = record['moodScore']?.toString() ?? '-';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$_searchedDateLabel 기록', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        Text('감정 점수: $mood점', style: const TextStyle(color: Colors.black87)),
        if (diary != null) ...[
          const SizedBox(height: 12),
          Text(diary['title']?.toString() ?? '일기', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            diary['content']?.toString() ?? '',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.black54, fontSize: 14),
          ),
        ] else
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('작성된 일기가 없습니다.', style: TextStyle(color: Colors.grey, fontSize: 13)),
          ),
      ],
    );
  }

  Widget _buildMonthlySummaryCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(24),
      width: double.infinity,
      decoration: BoxDecoration(color: const Color(0xFF3467A5), borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("이번 달 요약", style: TextStyle(color: Colors.white70, fontSize: 16)),
          const SizedBox(height: 8),
          Text("$nickname님의 마음 통계 🥝", style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryInfo("기록 횟수", "$recordCount회"),
              _buildSummaryInfo("주요 키워드/감정", topEmotion),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildAlertItem(Map<String, dynamic> alert) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFFF2F4F6), borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(alert['title']?.toString() ?? '알림', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 6),
          Text(alert['message']?.toString() ?? '', style: const TextStyle(color: Colors.black54, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildSummaryInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
