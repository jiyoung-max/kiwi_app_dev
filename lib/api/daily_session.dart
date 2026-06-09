import '../utils/local_date.dart';

class DailySession {
  static int moodScore = 5;
  static int? recordId;
  static String? recordDate;
  static List<int> keywordIds = [];
  static List<String> selectedKeywordNames = [];

  static bool isValidForToday() => recordDate == localToday();

  static void resetIfStale() {
    if (recordDate != null && !isValidForToday()) {
      reset();
    }
  }

  static void bindRecord(int id) {
    recordId = id;
    recordDate = localToday();
  }

  static void bindMoodOnly(int score) {
    moodScore = score;
    recordDate = localToday();
    recordId = null;
  }

  static void bindKeywords(List<String> names, {List<int>? ids}) {
    selectedKeywordNames = List<String>.from(names);
    if (ids != null) keywordIds = List<int>.from(ids);
  }

  static void reset() {
    moodScore = 5;
    recordId = null;
    recordDate = null;
    keywordIds = [];
    selectedKeywordNames = [];
  }
}
