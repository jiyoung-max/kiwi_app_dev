import 'package:flutter/material.dart';

class KiwiColors {
  static const primary = Color(0xFF3467A5);
  static const primaryDark = Color(0xFF1A237E);
  static const background = Color(0xFFFFFFFF);
  static const surface = Color(0xFFF2F4F6);
  static const chipSelected = Color(0xFF90CAF9);
  static const textPrimary = Color(0xFF191F28);
  static const textSecondary = Color(0xFF4E5968);
  static const textHint = Color(0xFF8B95A1);
  static const border = Color(0xFFE5E8EB);
}

ThemeData buildKiwiTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: KiwiColors.background,
    colorScheme: const ColorScheme.light(
      primary: KiwiColors.primary,
      onPrimary: Colors.white,
      surface: KiwiColors.background,
      onSurface: KiwiColors.textPrimary,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: KiwiColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: IconThemeData(color: KiwiColors.textPrimary),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: KiwiColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: KiwiColors.primary,
      inactiveTrackColor: KiwiColors.surface,
      thumbColor: KiwiColors.primary,
      overlayColor: KiwiColors.primary.withValues(alpha: 0.08),
      trackHeight: 4,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
    ),
  );
}

class KiwiPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool fullWidth;

  const KiwiPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.fullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}

class KiwiPageTitle extends StatelessWidget {
  final String text;
  final TextAlign align;

  const KiwiPageTitle({
    super.key,
    required this.text,
    this.align = TextAlign.center,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: align,
      style: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: KiwiColors.primaryDark,
        height: 1.45,
        letterSpacing: -0.3,
      ),
    );
  }
}

class KiwiSectionLabel extends StatelessWidget {
  final String text;

  const KiwiSectionLabel({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: KiwiColors.textPrimary,
      ),
    );
  }
}

Widget buildKiwiKeywordChip({
  required String name,
  required bool isSelected,
  required VoidCallback onTap,
  EdgeInsetsGeometry padding = const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
}) {
  return GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: padding,
      decoration: BoxDecoration(
        color: isSelected ? KiwiColors.chipSelected : KiwiColors.background,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: isSelected ? KiwiColors.chipSelected : KiwiColors.border,
        ),
      ),
      child: Text(
        '#$name',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: isSelected ? Colors.white : KiwiColors.textSecondary,
        ),
      ),
    ),
  );
}

Widget buildKiwiAddKeywordChip({required VoidCallback onTap}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
      decoration: BoxDecoration(
        color: KiwiColors.background,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: KiwiColors.border),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.add, size: 18, color: KiwiColors.textHint),
          SizedBox(width: 4),
          Text('추가', style: TextStyle(color: KiwiColors.textHint, fontSize: 16)),
        ],
      ),
    ),
  );
}

InputDecoration kiwiInputDecoration({required String hint}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: KiwiColors.textHint),
    filled: true,
    fillColor: KiwiColors.surface,
    contentPadding: const EdgeInsets.all(20),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
  );
}
