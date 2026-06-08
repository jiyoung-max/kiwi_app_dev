import 'package:flutter/material.dart';
import '../../api/api_service.dart';
import '../../theme/kiwi_theme.dart';
import 'dummy_keywords.dart';

class DiaryKeywordSection extends StatefulWidget {
  final Set<String> initialSelected;

  const DiaryKeywordSection({
    super.key,
    this.initialSelected = const {},
  });

  @override
  DiaryKeywordSectionState createState() => DiaryKeywordSectionState();
}

class DiaryKeywordSectionState extends State<DiaryKeywordSection> {
  List<String> _displayKeywords = List.from(kDummyKeywords);
  final Map<String, int> _keywordIdByName = {};
  late Set<String> _selectedKeywords;

  @override
  void initState() {
    super.initState();
    _selectedKeywords = Set.from(widget.initialSelected);
    _loadApiKeywords();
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

    setState(() {
      _keywordIdByName
        ..clear()
        ..addAll(idMap);
      _displayKeywords = display;
    });
  }

  Set<String> get selectedKeywords => Set.unmodifiable(_selectedKeywords);

  Future<List<int>> resolveSelectedKeywordIds() async {
    final ids = <int>[];
    for (final name in _selectedKeywords) {
      if (_keywordIdByName[name] != null) {
        ids.add(_keywordIdByName[name]!);
        continue;
      }
      final created = await ApiService().createKeyword(name);
      if (created?['keywordId'] != null) {
        final id = int.parse(created!['keywordId'].toString());
        _keywordIdByName[name] = id;
        ids.add(id);
      }
    }
    return ids;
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

              final created = await ApiService().createKeyword(name);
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

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        ..._displayKeywords.map((name) {
          final isSelected = _selectedKeywords.contains(name);
          return buildKiwiKeywordChip(
            name: name,
            isSelected: isSelected,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            onTap: () => setState(() {
              isSelected ? _selectedKeywords.remove(name) : _selectedKeywords.add(name);
            }),
          );
        }),
        buildKiwiAddKeywordChip(onTap: _showAddDialog),
      ],
    );
  }
}

List<String> parseKeywordNames(List<Map<String, dynamic>> records) {
  return records
      .map((item) => item['name']?.toString() ?? '')
      .where((name) => name.isNotEmpty)
      .toList();
}
