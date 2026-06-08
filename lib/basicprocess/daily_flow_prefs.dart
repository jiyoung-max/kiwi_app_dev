import 'package:shared_preferences/shared_preferences.dart';
import '../utils/local_date.dart';

class DailyFlowPrefs {
  static const String _skippedDateKey = 'daily_flow_skipped_date';
  static const String _completedDateKey = 'daily_flow_completed_date';

  static Future<void> markSkippedToday() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_skippedDateKey, localToday());
  }

  static Future<void> markCompletedToday() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_completedDateKey, localToday());
  }

  static Future<bool> isSkippedToday() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_skippedDateKey) == localToday();
  }

  static Future<bool> isCompletedToday() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_completedDateKey) == localToday();
  }

  /// 오늘(로컬 자정 기준) 이미 처리했는지 — 어제 기록은 자동 무시
  static Future<bool> isHandledToday() async {
    return await isSkippedToday() || await isCompletedToday();
  }

  /// 오늘 건너뛰기/완료 기록 초기화 (서버에 오늘 일기 없을 때 수동 재시작용)
  static Future<void> clearTodayFlags() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_skippedDateKey);
    await prefs.remove(_completedDateKey);
  }
}
