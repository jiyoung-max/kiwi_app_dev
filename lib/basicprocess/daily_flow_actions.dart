import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../theme/kiwi_theme.dart';
import '../utils/local_date.dart';
import 'daily_flow_prefs.dart';

/// 오늘 기본 프로세스를 보여줘야 하면 true
Future<bool> shouldShowDailyFlow() async {
  final today = localToday();
  final skipped = await DailyFlowPrefs.isSkippedToday();
  final completed = await DailyFlowPrefs.isCompletedToday();
  final hasDiary = await ApiService().hasTodayDiary();

  if (kDebugMode) {
    debugPrint('[DailyFlow] today=$today skipped=$skipped completed=$completed hasDiary=$hasDiary');
  }

  if (skipped || completed) return false;
  if (hasDiary) return false;
  return true;
}

Future<void> skipDailyFlow(BuildContext context) async {
  await DailyFlowPrefs.markSkippedToday();
  if (!context.mounted) return;
  Navigator.of(context).pushNamedAndRemoveUntil('/main', (route) => false);
}

Future<void> completeDailyFlow(BuildContext context) async {
  await DailyFlowPrefs.markCompletedToday();
  if (!context.mounted) return;
  Navigator.of(context).pushNamedAndRemoveUntil('/main', (route) => false);
}

Future<void> startDailyFlow(BuildContext context) async {
  if (!context.mounted) return;
  Navigator.of(context).pushNamedAndRemoveUntil('/dailyMood', (route) => false);
}

Future<void> maybeStartDailyFlow(BuildContext context) async {
  if (!context.mounted) return;
  if (!await shouldShowDailyFlow()) return;

  final currentRoute = ModalRoute.of(context)?.settings.name;
  const dailyRoutes = {'/dailyMood', '/dailyKeyword', '/daily3Diary'};
  if (currentRoute != null && dailyRoutes.contains(currentRoute)) return;

  await startDailyFlow(context);
}

Widget buildDailySkipButton(BuildContext context) {
  return TextButton(
    onPressed: () => skipDailyFlow(context),
    child: const Text(
      '건너뛰기',
      style: TextStyle(
        color: KiwiColors.textSecondary,
        fontWeight: FontWeight.w600,
        fontSize: 15,
      ),
    ),
  );
}
