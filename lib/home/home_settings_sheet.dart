import 'package:flutter/material.dart';
import '../api/api_service.dart';
import 'equipped_hat_prefs.dart';
import '../theme/kiwi_theme.dart';

Future<void> showHomeSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return Container(
        decoration: const BoxDecoration(
          color: KiwiColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: KiwiColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Row(
                  children: [
                    Icon(Icons.settings_rounded, color: KiwiColors.primary, size: 22),
                    SizedBox(width: 10),
                    Text(
                      '설정',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: KiwiColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _SettingsTile(
                  icon: Icons.logout_rounded,
                  label: '로그아웃',
                  color: Colors.redAccent,
                  onTap: () => _handleLogout(context, sheetContext),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<void> _handleLogout(BuildContext rootContext, BuildContext sheetContext) async {
  final confirmed = await showDialog<bool>(
    context: rootContext,
    builder: (dialogContext) => AlertDialog(
      title: const Text('로그아웃'),
      content: const Text('로그아웃 하시겠어요?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('취소')),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('로그아웃', style: TextStyle(color: Colors.redAccent)),
        ),
      ],
    ),
  );

  if (confirmed != true || !rootContext.mounted) return;

  Navigator.pop(sheetContext);
  await EquippedAppearancePrefs.clear();
  await ApiService().logout();

  if (!rootContext.mounted) return;
  Navigator.of(rootContext).pushNamedAndRemoveUntil('/auth', (route) => false);
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: KiwiColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
