class DailySession {
  static int moodScore = 5;
  static int? recordId;
  static List<int> keywordIds = [];

  static void reset() {
    moodScore = 5;
    recordId = null;
    keywordIds = [];
  }
}
