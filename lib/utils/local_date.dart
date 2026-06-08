/// 기기 로컬 시간 기준 오늘 날짜 (자정 이후 날짜가 바뀜)
String localToday() {
  final now = DateTime.now();
  final year = now.year.toString().padLeft(4, '0');
  final month = now.month.toString().padLeft(2, '0');
  final day = now.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
