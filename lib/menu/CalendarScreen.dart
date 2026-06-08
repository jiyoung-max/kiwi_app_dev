import 'package:flutter/material.dart';
import '../api/api_service.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({Key? key}) : super(key: key);

  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDate = DateTime.now();
  Map<int, int> _moodByDay = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    setState(() => _isLoading = true);
    final records = await ApiService().getMonthlyRecords(_selectedDate.year, _selectedDate.month);
    final moodByDay = <int, int>{};
    for (final record in records) {
      final dateStr = record['recordDate']?.toString() ?? '';
      final score = record['moodScore'];
      if (dateStr.length >= 10 && score != null) {
        final day = int.tryParse(dateStr.substring(8, 10));
        if (day != null) moodByDay[day] = int.parse(score.toString());
      }
    }
    if (!mounted) return;
    setState(() {
      _moodByDay = moodByDay;
      _isLoading = false;
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _loadRecords();
    }
  }

  IconData _getEmotionIcon(int score) {
    if (score >= 8) return Icons.sentiment_very_satisfied;
    if (score >= 6) return Icons.sentiment_satisfied;
    if (score >= 4) return Icons.sentiment_neutral;
    if (score >= 2) return Icons.sentiment_dissatisfied;
    return Icons.sentiment_very_dissatisfied;
  }

  Color _getEmotionColor(int score) {
    if (score >= 7) return Colors.green;
    if (score >= 4) return Colors.orangeAccent;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateTime(_selectedDate.year, _selectedDate.month + 1, 0).day;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month, color: Color(0xFF3467A5), size: 36),
                  const SizedBox(width: 10),
                  const Text("캘린더", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF3467A5))),
                ],
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFFF2F4F6), borderRadius: BorderRadius.circular(25)),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () => _selectDate(context),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 15),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 5)],
                          ),
                          child: Text(
                            "${_selectedDate.year} / ${_selectedDate.month}",
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF3467A5)),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: ["월", "화", "수", "목", "금"]
                            .map((day) => Text(day, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black45)))
                            .toList(),
                      ),
                    ),
                    Expanded(
                      child: _isLoading
                          ? const Center(child: CircularProgressIndicator(color: Color(0xFF3467A5)))
                          : GridView.builder(
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 5,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.65,
                              ),
                              itemCount: daysInMonth,
                              itemBuilder: (context, index) {
                                final day = index + 1;
                                final score = _moodByDay[day];

                                return Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 4))],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text("$day", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
                                      const SizedBox(height: 10),
                                      Icon(
                                        score != null ? _getEmotionIcon(score) : Icons.remove_circle_outline,
                                        size: 38,
                                        color: score != null ? _getEmotionColor(score) : Colors.grey.shade300,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
