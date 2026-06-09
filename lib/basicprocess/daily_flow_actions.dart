import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../api/daily_session.dart';
import '../utils/local_date.dart';

/// 오늘 완성된 일기가 없으면 기본 프로세스 표시
Future<bool> shouldShowDailyFlow() async {
  final today = localToday();
  final hasDiary = await ApiService().hasTodayDiary();

  if (kDebugMode) {
    debugPrint('[DailyFlow] today=$today hasDiary=$hasDiary');
  }

  return !hasDiary;
}

Future<void> completeDailyFlow(BuildContext context) async {
  if (!context.mounted) return;
  Navigator.of(context).pushNamedAndRemoveUntil('/main', (route) => false);
}

Future<void> startDailyFlow(BuildContext context) async {
  if (!await ApiService().hasLocalSession()) {
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/auth', (route) => false);
    return;
  }

  DailySession.reset();
  if (!context.mounted) return;
  Navigator.of(context).pushNamedAndRemoveUntil('/dailyMood', (route) => false);
}

Future<void> exitDailyFlowToMain(BuildContext context) async {
  if (!context.mounted) return;
  Navigator.of(context).pushNamedAndRemoveUntil('/main', (route) => false);
}

Future<void> maybeStartDailyFlow(BuildContext context) async {
  if (!context.mounted) return;
  if (!await shouldShowDailyFlow()) return;

  final currentRoute = ModalRoute.of(context)?.settings.name;
  const dailyRoutes = {'/dailyMood', '/dailyKeyword', '/daily3Diary'};
  if (currentRoute != null && dailyRoutes.contains(currentRoute)) return;

  await startDailyFlow(context);
}

Future<int?> ensureDailySessionRecord() async {
  DailySession.resetIfStale();
  if (DailySession.recordId != null) return DailySession.recordId;

  for (var attempt = 0; attempt < 2; attempt++) {
    final recordId = await ApiService().ensureTodayRecord(DailySession.moodScore);
    if (recordId != null) {
      DailySession.bindRecord(recordId);
      return recordId;
    }
    if (attempt == 0 && await ApiService().refreshToken()) continue;
    break;
  }
  return null;
}
