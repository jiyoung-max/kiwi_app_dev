import 'package:flutter/material.dart';

import '../../api/think_tool_definitions.dart';
import '../../theme/kiwi_theme.dart';
import 'thinking_tool_create_screen.dart';
import 'thinking_tool_session_detail_screen.dart';
import '../../api/api_service.dart';

class ThinkToolScreen extends StatefulWidget {
  const ThinkToolScreen({super.key});

  @override
  State<ThinkToolScreen> createState() => _ThinkToolScreenState();
}

class _ThinkToolScreenState extends State<ThinkToolScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _sessions = [];

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() => _isLoading = true);

    final sessions = await ApiService().loadAllThinkingToolSessions();
    if (!mounted) return;

    setState(() {
      _sessions = sessions;
      _isLoading = false;
    });
  }

  Future<void> _openCreateFlow() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const ThinkingToolCreateScreen()),
    );

    if (created == true && mounted) {
      await _loadSessions();
    }
  }

  void _openDetail(Map<String, dynamic> session) {
    final recordId = int.tryParse('${session['recordId']}');
    final sessionId = int.tryParse('${session['sessionId']}');
    if (recordId == null || sessionId == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ThinkingToolSessionDetailScreen(
          recordId: recordId,
          sessionId: sessionId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.psychology, color: KiwiColors.primary, size: 32),
                  const SizedBox(width: 8),
                  const Text(
                    '생각 정리 도구',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: KiwiColors.primary,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _isLoading ? null : _loadSessions,
                    icon: const Icon(Icons.refresh_rounded, color: KiwiColors.textSecondary),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: KiwiColors.primary))
                  : _sessions.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: _loadSessions,
                          color: KiwiColors.primary,
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                            itemCount: _sessions.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (context, index) => _buildSessionCard(_sessions[index]),
                          ),
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: KiwiColors.primary,
        onPressed: _openCreateFlow,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.psychology_outlined, size: 64, color: KiwiColors.primary.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            const Text(
              '저장된 생각 정리가 없어요',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: KiwiColors.textSecondary),
            ),
            const SizedBox(height: 8),
            const Text(
              '오른쪽 아래 + 버튼을 눌러\n새 생각 정리를 시작해 보세요.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: KiwiColors.textHint, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionCard(Map<String, dynamic> session) {
    final toolCode = session['toolCode']?.toString() ?? '';
    final tool = findThinkToolDefinition(toolCode);
    final toolTitle = tool?.title ?? '생각 정리';
    final tagName = session['tagName']?.toString() ?? '';
    final date = session['date']?.toString() ?? '';
    final preview = session['preview']?.toString() ?? '';
    final before = session['beforeEmotionScore'];
    final after = session['afterEmotionScore'];

    return GestureDetector(
      onTap: () => _openDetail(session),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: KiwiColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(tool?.icon ?? Icons.psychology, color: KiwiColors.primary, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    toolTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: KiwiColors.textPrimary,
                    ),
                  ),
                ),
                Text(date, style: const TextStyle(fontSize: 12, color: KiwiColors.textHint)),
              ],
            ),
            if (tagName.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  tagName,
                  style: const TextStyle(fontSize: 12, color: KiwiColors.primary, fontWeight: FontWeight.w600),
                ),
              ),
            ],
            if (preview.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                preview,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, color: KiwiColors.textSecondary, height: 1.4),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                _buildScoreLabel('활동 전', before),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded, size: 14, color: KiwiColors.textHint),
                const SizedBox(width: 8),
                _buildScoreLabel('활동 후', after),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreLabel(String label, dynamic score) {
    return Text(
      '$label ${score ?? '-'}점',
      style: const TextStyle(fontSize: 12, color: KiwiColors.textHint),
    );
  }
}
