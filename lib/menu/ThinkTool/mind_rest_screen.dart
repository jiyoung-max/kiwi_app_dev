import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../api/api_service.dart';
import '../../api/think_tool_codes.dart';
import 'thinking_tool_questions_screen.dart';

class MindRestScreen extends StatefulWidget {
  final int tagId;
  final String tagName;

  const MindRestScreen({
    super.key,
    required this.tagId,
    required this.tagName,
  });

  @override
  State<MindRestScreen> createState() => _MindRestScreenState();
}

class _MindRestScreenState extends State<MindRestScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  bool _isSearchActive = false;
  bool _isMenuOpen = false;
  bool _isLoading = true;

  List<Map<String, dynamic>> _savedMemories = [];

  @override
  void initState() {
    super.initState();
    _loadMemories();
  }

  Future<void> _loadMemories() async {
    setState(() => _isLoading = true);
    final memories = await ApiService().loadCalmMindMemories();
    if (!mounted) return;
    setState(() {
      _savedMemories = memories;
      _isLoading = false;
    });
  }

  Future<void> _navigateToAddScreen() async {
    setState(() => _isMenuOpen = false);

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => ThinkingToolQuestionsScreen(
          tagId: widget.tagId,
          tagName: widget.tagName,
          toolCode: ThinkToolCodes.calmMind,
        ),
      ),
    );

    if (result == true && mounted) {
      await _loadMemories();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredMemories = _savedMemories.where((memory) {
      if (_searchQuery.isEmpty) return true;
      final query = _searchQuery.toLowerCase();
      final title = (memory['title']?.toString() ?? '').toLowerCase();
      final content = (memory['content']?.toString() ?? '').toLowerCase();
      return title.contains(query) || content.contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xfff2f4f6),
      appBar: AppBar(
        backgroundColor: const Color(0xfff2f4f6),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xff4e5968)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          '마음 쉬어 가기',
          style: TextStyle(
            color: Color(0xff191f28),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isSearchActive)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _searchQuery = value),
                      style: const TextStyle(color: Color(0xff191f28), fontSize: 15),
                      decoration: InputDecoration(
                        hintText: '찾고 싶은 기억의 키워드를 입력해 보세요.',
                        hintStyle: const TextStyle(color: Color(0xffb0b8c1), fontSize: 14),
                        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xff8b95a1)),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.cancel_rounded, color: Color(0xffb0b8c1)),
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _searchQuery = '';
                              _isSearchActive = false;
                            });
                          },
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14.0),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Color(0xff3182f6)))
                    : filteredMemories.isEmpty
                        ? _buildEmptyState(isSearching: _searchQuery.isNotEmpty)
                        : _buildMemoryList(filteredMemories),
              ),
            ],
          ),
          if (_isMenuOpen)
            GestureDetector(
              onTap: () => setState(() => _isMenuOpen = false),
              child: Container(
                color: Colors.black.withOpacity(0.1),
                width: double.infinity,
                height: double.infinity,
              ),
            ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (_isMenuOpen) ...[
            _buildMiniFAB(
              icon: Icons.search_rounded,
              label: '추억 검색',
              onPressed: () {
                setState(() {
                  _isSearchActive = true;
                  _isMenuOpen = false;
                });
              },
            ),
            const SizedBox(height: 12),
            _buildMiniFAB(
              icon: Icons.edit_rounded,
              label: '추억 추가',
              onPressed: _navigateToAddScreen,
            ),
            const SizedBox(height: 12),
          ],
          FloatingActionButton(
            backgroundColor: const Color(0xff3182f6),
            elevation: 4,
            shape: const CircleBorder(),
            onPressed: () => setState(() => _isMenuOpen = !_isMenuOpen),
            child: AnimatedRotation(
              turns: _isMenuOpen ? 0.125 : 0,
              duration: const Duration(milliseconds: 200),
              child: const Icon(Icons.add, color: Colors.white, size: 28),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniFAB({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4),
            ],
          ),
          child: Text(
            label,
            style: const TextStyle(color: Color(0xff4e5968), fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 8),
        FloatingActionButton.small(
          heroTag: label,
          backgroundColor: Colors.white,
          elevation: 3,
          shape: const CircleBorder(),
          onPressed: onPressed,
          child: Icon(icon, color: const Color(0xff3182f6), size: 20),
        ),
      ],
    );
  }

  Widget _buildEmptyState({required bool isSearching}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSearching ? Icons.search_off_rounded : Icons.wb_sunny_rounded,
            size: 64,
            color: const Color(0xff3182f6).withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            isSearching ? '검색 결과가 없어요' : '아직 등록된 기억이 없어요',
            style: const TextStyle(color: Color(0xff4e5968), fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            isSearching ? '다른 단어로 다시 검색해 보세요.' : '하단의 + 버튼을 눌러\n행복했던 순간을 기록해 보세요.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xff8b95a1), fontSize: 14, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildMemoryList(List<Map<String, dynamic>> memories) {
    return GridView.builder(
      padding: const EdgeInsets.all(24.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.75,
      ),
      itemCount: memories.length,
      itemBuilder: (context, index) {
        final memory = memories[index];
        final title = memory['title']?.toString() ?? '';
        final content = memory['content']?.toString() ?? '';
        final preview = content.isNotEmpty ? content : title;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: _buildMemoryImage(memory['image']),
              ),
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title.isNotEmpty && content.isNotEmpty)
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xff191f28),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      if (title.isNotEmpty && content.isNotEmpty) const SizedBox(height: 4),
                      Text(
                        preview,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xff333d4b),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        memory['date']?.toString() ?? '',
                        style: const TextStyle(
                          color: Color(0xff8b95a1),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMemoryImage(dynamic image) {
    if (image == null || kIsWeb) {
      return Container(
        width: double.infinity,
        color: const Color(0xffe8f3ff),
        child: const Icon(Icons.image_rounded, color: Color(0xffb0b8c1), size: 32),
      );
    }

    return Image.file(
      image as File,
      fit: BoxFit.cover,
      width: double.infinity,
    );
  }
}
