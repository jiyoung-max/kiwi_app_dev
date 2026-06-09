import 'package:flutter/material.dart';
import 'think_tool_codes.dart';

class ThinkToolDefinition {
  final String code;
  final String title;
  final IconData icon;

  const ThinkToolDefinition({
    required this.code,
    required this.title,
    required this.icon,
  });
}

const thinkToolDefinitions = <ThinkToolDefinition>[
  ThinkToolDefinition(
    code: ThinkToolCodes.rethinkThought,
    title: '생각 다시 보기',
    icon: Icons.refresh_rounded,
  ),
  ThinkToolDefinition(
    code: ThinkToolCodes.newPerspective,
    title: '다른 시선에서 바라보기',
    icon: Icons.remove_red_eye_outlined,
  ),
  ThinkToolDefinition(
    code: ThinkToolCodes.emotionFact,
    title: '느낌과 사실 나누기',
    icon: Icons.library_books_outlined,
  ),
  ThinkToolDefinition(
    code: ThinkToolCodes.worstThought,
    title: '최악의 생각 살펴보기',
    icon: Icons.warning_amber_rounded,
  ),
  ThinkToolDefinition(
    code: ThinkToolCodes.calmMind,
    title: '마음 쉬어가기',
    icon: Icons.self_improvement_rounded,
  ),
  ThinkToolDefinition(
    code: ThinkToolCodes.breathStabilize,
    title: '호흡하고 안정 찾기',
    icon: Icons.air_rounded,
  ),
];

ThinkToolDefinition? findThinkToolDefinition(String code) {
  for (final tool in thinkToolDefinitions) {
    if (tool.code == code) return tool;
  }
  return null;
}
