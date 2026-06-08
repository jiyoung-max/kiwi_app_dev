import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../basicprocess/daily_flow_actions.dart';
import '../theme/kiwi_theme.dart';

class AppStartScreen extends StatefulWidget {
  const AppStartScreen({super.key});

  @override
  State<AppStartScreen> createState() => _AppStartScreenState();
}

class _AppStartScreenState extends State<AppStartScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final isLoggedIn = await ApiService().restoreSession();

    if (!mounted) return;
    if (!isLoggedIn) {
      Navigator.of(context).pushReplacementNamed('/auth');
      return;
    }

    final showDailyFlow = await shouldShowDailyFlow();
    if (!mounted) return;
    if (!mounted) return;
    if (showDailyFlow) {
      await startDailyFlow(context);
    } else {
      Navigator.of(context).pushReplacementNamed('/main');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: KiwiColors.background,
      body: Center(
        child: CircularProgressIndicator(color: KiwiColors.primary),
      ),
    );
  }
}
