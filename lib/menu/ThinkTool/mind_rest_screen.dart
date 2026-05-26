import 'dart:io';
import 'package:flutter/material.dart';
import 'mind_rest_add_screen.dart'; // 같은 폴더 내 임포트

class MindRestScreen extends StatefulWidget {
  const MindRestScreen({super.key});

  @override
  State<MindRestScreen> createState() => _MindRestScreenState();
}

class _MindRestScreenState extends State<MindRestScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  
  bool _isSearchActive = false; // 검색창 활성화 여부
  bool _isMenuOpen = false;     // 하단 + 버튼 메뉴 열림 여부

  // 샘플 데이터 리스트
  final List<Map<String, dynamic>> _savedMemories = [
    {
      'image': null,
      'content': '날씨 좋은 날 공원에서 가만히 바람 맞으면서 따뜻한 라떼 마셨던 날. 아무 걱정 없이 평온했다.',
      'date': '2026.05.24'
    },
    {
      'image': null,
      'content': '맛있는 디저트 카페를 발견해서 친구랑 하루 종일 수다 떨었던 날! 소소하지만 정말 행복했다.',
      'date': '2026.05.18'
    },
  ];

  // 추억 추가 화면 이동
  Future<void> _navigateToAddScreen() async {
    setState(() {
      _isMenuOpen = false; // 메뉴 닫기
    });
    
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (context) => const MindRestAddScreen()),
    );

    if (result != null && mounted) {
      setState(() {
        _savedMemories.insert(0, result);
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 검색어 필터링
    final filteredMemories = _savedMemories.where((memory) {
      final content = memory['content']?.toString() ?? "";
      return content.contains(_searchQuery);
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
              // 1. 검색창 영역 (메뉴에서 검색 버튼을 누르면 상단에 나타남)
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
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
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
                              _searchQuery = "";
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

              // 2. 리스트 영역
              Expanded(
                child: filteredMemories.isEmpty
                    ? _buildEmptyState(isSearching: _searchQuery.isNotEmpty)
                    : _buildMemoryList(filteredMemories),
              ),
            ],
          ),

          // 배경을 흐리게 하거나 메뉴 닫기용 터치 영역 (메뉴가 열렸을 때만 작동)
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

      // 3. 하단 일기장 스타일의 버튼 구성
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 플러스 버튼 누르면 위로 쏙 올라오는 서브 메뉴들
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
          // 메인 동그라미 플러스(+) 버튼
          FloatingActionButton(
            backgroundColor: const Color(0xff3182f6),
            elevation: 4,
            shape: const CircleBorder(),
            onPressed: () {
              setState(() {
                _isMenuOpen = !_isMenuOpen;
              });
            },
            child: AnimatedRotation(
              turns: _isMenuOpen ? 0.125 : 0, // 열릴 때 X자로 부드럽게 회전 연출
              duration: const Duration(milliseconds: 200),
              child: const Icon(Icons.add, color: Colors.white, size: 28),
            ),
          ),
        ],
      ),
    );
  }

  // 작은 서브 원형 버튼 빌더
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
          heroTag: label, // 에러 방지용 고유 태그
          backgroundColor: Colors.white,
          elevation: 3,
          shape: const CircleBorder(),
          onPressed: onPressed,
          child: Icon(icon, color: const Color(0xff3182f6), size: 20),
        ),
      ],
    );
  }

  // 데이터 없을 때 화면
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

  // 기억 그리드 리스트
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
                child: memory['image'] != null
                    ? Image.file(
                        memory['image'] as File,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      )
                    : Container(
                        width: double.infinity,
                        color: const Color(0xffe8f3ff),
                        child: const Icon(Icons.image_rounded, color: Color(0xffb0b8c1), size: 32),
                      ),
              ),
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        memory['content'] ?? '',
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
                        memory['date'] ?? '',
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
}