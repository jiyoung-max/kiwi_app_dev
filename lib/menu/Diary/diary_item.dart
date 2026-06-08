class DiaryItem {
  final int diaryId;
  final int recordId;
  final String title;
  final String content;
  final String date;
  final int score;
  final List<String> keywords;

  DiaryItem({
    required this.diaryId,
    required this.recordId,
    required this.title,
    required this.content,
    required this.date,
    required this.score,
    this.keywords = const [],
  });
}
