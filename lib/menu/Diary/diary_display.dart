import 'package:flutter/material.dart';
import '../../theme/kiwi_theme.dart';
import 'dummy_keywords.dart';

IconData moodScoreIcon(int score) {
  if (score >= 8) return Icons.sentiment_very_satisfied;
  if (score >= 6) return Icons.sentiment_satisfied;
  if (score >= 4) return Icons.sentiment_neutral;
  if (score >= 2) return Icons.sentiment_dissatisfied;
  return Icons.sentiment_very_dissatisfied;
}

Widget buildMoodScoreReadOnly(int score, {bool compact = false}) {
  if (compact) {
    return Row(
      children: [
        Icon(moodScoreIcon(score), color: KiwiColors.primary, size: 22),
        const SizedBox(width: 8),
        Text(
          '기분 스코어 $score점',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: KiwiColors.textSecondary,
          ),
        ),
      ],
    );
  }

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    decoration: BoxDecoration(
      color: KiwiColors.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Text(
          '$score',
          style: const TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: KiwiColors.primary,
            height: 1,
          ),
        ),
        const Text(
          ' / 10',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: KiwiColors.textHint),
        ),
        const Spacer(),
        Icon(moodScoreIcon(score), color: KiwiColors.primary, size: 32),
      ],
    ),
  );
}

Widget buildDiaryKeywordChips(List<String> selectedKeywords) {
  final selected = selectedKeywords.toSet();
  final extraKeywords = selectedKeywords.where((k) => !kDummyKeywords.contains(k)).toList();

  return Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      ...kDummyKeywords.map((name) => _readOnlyChip(name, selected.contains(name))),
      ...extraKeywords.map((name) => _readOnlyChip(name, true)),
    ],
  );
}

Widget _readOnlyChip(String name, bool isSelected) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: isSelected ? KiwiColors.chipSelected : KiwiColors.background,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: isSelected ? KiwiColors.chipSelected : KiwiColors.border,
      ),
    ),
    child: Text(
      '#$name',
      style: TextStyle(
        color: isSelected ? Colors.white : KiwiColors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}
