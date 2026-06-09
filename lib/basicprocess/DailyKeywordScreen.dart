import 'dart:async';

import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../api/daily_session.dart';
import '../menu/Diary/dummy_keywords.dart';
import '../theme/kiwi_theme.dart';
import 'daily_flow_actions.dart';

class DailyKeywordScreen extends StatefulWidget {
  const DailyKeywordScreen({Key? key}) : super(key: key);
  @override
  _DailyKeywordScreenState createState() => _DailyKeywordScreenState();
}

class _DailyKeywordScreenState extends State<DailyKeywordScreen> {
  List<String> _displayKeywords = List.from(kDummyKeywords);
  final Map<String, int> _keywordIdByName = {};
  final Set<String> _selectedKeywords = {};

  @override
  void initState() {
    super.initState();
    _loadApiKeywords();
    unawaited(_prepareRecordInBackground());
  }

  Future<void> _prepareRecordInBackground() async {
    await ensureDailySessionRecord();
  }

  Future<void> _loadApiKeywords() async {
    final apiKeywords = await ApiService().getMyKeywords();
    if (!mounted) return;

    final display = List<String>.from(kDummyKeywords);
    final idMap = <String, int>{};

    for (final item in apiKeywords) {
      final name = item['name']?.toString() ?? '';
      final id = item['keywordId'];
      if (name.isEmpty || id == null) continue;
      idMap[name] = int.parse(id.toString());
      if (!kDummyKeywords.contains(name) && !display.contains(name)) {
        display.add(name);
      }
    }

    for (final name in kDummyKeywords) {
      if (idMap.containsKey(name)) continue;
      final keyword = await ApiService().findOrCreateKeyword(name);
      final id = keyword?['keywordId'];
      if (id != null) idMap[name] = int.parse(id.toString());
    }

    if (!mounted) return;
    setState(() {
      _keywordIdByName
        ..clear()
        ..addAll(idMap);
      _displayKeywords = display;
    });
  }

  void _showAddDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('키워드 추가'),
        content: TextField(
          controller: controller,
          decoration: kiwiInputDecoration(hint: '새로운 키워드를 입력하세요'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
          TextButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              Navigator.pop(context);

              if (_displayKeywords.contains(name)) {
                setState(() => _selectedKeywords.add(name));
                return;
              }

              final created = await ApiService().findOrCreateKeyword(name);
              if (!mounted) return;

              setState(() {
                _displayKeywords.add(name);
                _selectedKeywords.add(name);
                if (created?['keywordId'] != null) {
                  _keywordIdByName[name] = int.parse(created!['keywordId'].toString());
                }
              });
            },
            child: const Text('추가'),
          ),
        ],
      ),
    );
  }

  Future<List<int>> _resolveSelectedKeywordIds() async {
    final ids = <int>[];
    for (final name in _selectedKeywords) {
      if (_keywordIdByName[name] != null) {
        ids.add(_keywordIdByName[name]!);
        continue;
      }
      final keyword = await ApiService().findOrCreateKeyword(name);
      final id = keyword?['keywordId'];
      if (id == null) continue;
      final parsed = int.parse(id.toString());
      _keywordIdByName[name] = parsed;
      ids.add(parsed);
    }
    return ids;
  }

  Future<void> _syncKeywordsToServer(List<String> selected) async {
    final recordId = await ensureDailySessionRecord();
    if (recordId == null) return;

    final keywordIds = await _resolveSelectedKeywordIds();
    if (keywordIds.isEmpty) return;

    final success = await ApiService().replaceRecordKeywords(recordId, keywordIds);
    if (success) {
      DailySession.bindKeywords(selected, ids: keywordIds);
    }
  }

  Future<void> _handleNext() async {
    if (_selectedKeywords.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('키워드를 하나 이상 선택해주세요.')),
      );
      return;
    }

    final selected = _selectedKeywords.toList();
    DailySession.bindKeywords(selected);

    if (!mounted) return;
    Navigator.of(context).pushNamed('/daily3Diary');

    unawaited(_syncKeywordsToServer(selected));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KiwiColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 12),
              const KiwiPageTitle(text: '오늘을 설명하는 키워드'),
              const SizedBox(height: 48),
              Expanded(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 14,
                    alignment: WrapAlignment.center,
                    children: [
                      ..._displayKeywords.map((name) {
                        final isSelected = _selectedKeywords.contains(name);
                        return buildKiwiKeywordChip(
                          name: name,
                          isSelected: isSelected,
                          onTap: () => setState(() {
                            isSelected ? _selectedKeywords.remove(name) : _selectedKeywords.add(name);
                          }),
                        );
                      }),
                      buildKiwiAddKeywordChip(onTap: _showAddDialog),
                    ],
                  ),
                ),
              ),
              KiwiPrimaryButton(
                label: '선택 완료',
                onPressed: _handleNext,
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}
