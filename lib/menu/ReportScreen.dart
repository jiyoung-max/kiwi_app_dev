import 'package:flutter/material.dart';

class ReportItem {
  final String title;
  final String dateRange;
  final String reportId;

  ReportItem({required this.title, required this.dateRange, required this.reportId});
}

class ReportScreen extends StatefulWidget {
  const ReportScreen({Key? key}) : super(key: key);

  @override
  _ReportScreenState createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final List<ReportItem> _weeklyReports = [
    ReportItem(title: "4월 4주차 보고서", dateRange: "2026.04.20 - 2026.04.26", reportId: "101"),
    ReportItem(title: "4월 3주차 보고서", dateRange: "2026.04.13 - 2026.04.19", reportId: "102"),
  ];

  int recordCount = 15; 
  String topEmotion = "행복";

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
                    children: [
                      const Icon(Icons.bar_chart, color: Color(0xFF3467A5), size: 36),
                      const SizedBox(width: 10),
                      const Text(
                        "리포트",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3467A5),
                        ),
                      ),
                    ],
                  ),
                ),
                _buildMonthlySummaryCard(),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  child: Row(
                    children: [
                      Text("주간 감정 보고서", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Expanded(
                  child: _weeklyReports.isEmpty 
                    ? const Center(child: Text("생성된 리포트가 없습니다.")) 
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _weeklyReports.length,
                        itemBuilder: (context, index) {
                          return _buildWeeklyReportItem(_weeklyReports[index]);
                        },
                      ),
                ),
              ],
            ),
            Positioned(
              bottom: 20,
              right: 20,
              child: PopupMenuButton<String>(
                offset: const Offset(0, -60),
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
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(
                    value: 'search',
                    child: Row(
                      children: [
                        Icon(Icons.search, color: Colors.black54),
                        SizedBox(width: 10),
                        Text('리포트 찾기'),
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

  Widget _buildMonthlySummaryCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(24),
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF3467A5),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("이번 달 요약", style: TextStyle(color: Colors.white70, fontSize: 16)),
          const SizedBox(height: 8),
          const Text("지영님의 마음 통계 🥝", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryInfo("기록 횟수", "$recordCount회"),
              _buildSummaryInfo("가장 많이 느낀 감정", topEmotion),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildWeeklyReportItem(ReportItem report) {
    return GestureDetector(
      onTap: () {
        print("${report.title} 상세보기 클릭");
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F4F6),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: const Icon(Icons.description_outlined, color: Color(0xFF3467A5)),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(report.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(report.dateRange, style: const TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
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