import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';
import '../../api/think_tool_codes.dart';
import 'thinking_tool_questions_screen.dart';

class MeditationCalmScreen extends StatefulWidget {
  final int tagId;
  final String tagName;

  const MeditationCalmScreen({
    super.key,
    required this.tagId,
    required this.tagName,
  });

  @override
  State<MeditationCalmScreen> createState() => _MeditationCalmScreenState();
}

class _MeditationCalmScreenState extends State<MeditationCalmScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  String _selectedEnvironment = '숲';
  bool _isPlaying = false;
  
  Timer? _timer;
  
  // 세트 및 타이머 관리 변수
  int _currentSet = 1; 
  int _remainingSeconds = 5 * 60; // 1세트당 5분으로 설정 (4분 배경음 + 1분 호흡)
  bool _isFinished = false;       // 3세트(총 15분) 완료 체크 변수

  // 🔥 새로 추가하신 실제 음원 파일명과 경로로 완벽 매칭!
  final Map<String, String> _audioFiles = {
    '숲': 'audio/tree.mp3',
    '바다': 'audio/sea.mp3',
    '불': 'audio/fire.mp3',
  };

  // UI에 보여줄 아이콘도 환경에 맞게 변경
  final Map<String, IconData> _environmentIcons = {
    '숲': Icons.forest_rounded,
    '바다': Icons.waves_rounded,
    '불': Icons.local_fire_department_rounded,
  };

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (_remainingSeconds > 0) {
        if (mounted) {
          setState(() {
            _remainingSeconds--;
          });
        }
        
        // 5분 중 마지막 1분(60초 이하)이 남으면 호흡 시간이므로 오디오 자동 일시정지
        if (_remainingSeconds == 60) {
          await _audioPlayer.pause();
        }
      } else {
        _moveToNextSet();
      }
    });
  }

  void _moveToNextSet() async {
    if (_currentSet < 3) {
      if (mounted) {
        setState(() {
          _currentSet++;
          _remainingSeconds = 5 * 60; // 다음 세트도 다시 5분(05:00)으로 리셋
        });
      }
      // 새 세트가 시작되었으므로 다시 해당 배경음 재생
      String? audioPath = _audioFiles[_selectedEnvironment];
      if (audioPath != null) {
        await _audioPlayer.play(AssetSource(audioPath));
      }
    } else {
      // 3세트 호흡까지 모두 종료 (총 15분 완벽 완료)
      _timer?.cancel();
      await _audioPlayer.stop();
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _isFinished = true; // 완료 상태로 변경 ➡️ 리셋 버튼 노출 조건 활성화
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('총 15분의 명상 세트를 모두 완료했습니다!')),
        );
        final saved = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (context) => ThinkingToolQuestionsScreen(
              tagId: widget.tagId,
              tagName: widget.tagName,
              toolCode: ThinkToolCodes.breathStabilize,
            ),
          ),
        );
        if (saved == true && mounted) {
          Navigator.pop(context, true);
        }
      }
    }
  }

  void _pauseTimer() {
    _timer?.cancel();
  }

  void _resetMeditation() {
    _timer?.cancel();
    _audioPlayer.stop();
    if (mounted) {
      setState(() {
        _isPlaying = false;
        _currentSet = 1;
        _remainingSeconds = 5 * 60; // 05:00 초기 상태로 세팅
        _isFinished = false; 
      });
    }
  }

  String _formatDuration(int totalSeconds) {
    int minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // 실시간 집중/호흡 안내 문구 제어
  String _getPhaseInstruction(int totalSeconds) {
    if (_isFinished) return '명상이 완료되었습니다.';
    
    if (totalSeconds > 60) {
      return '🌿 지금은 배경음에 집중하는 시간입니다 (4분)';
    } else if (totalSeconds > 0) {
      return '😮 지금은 호흡에 집중하는 시간입니다 (1분)';
    } else {
      return '명상이 완료되었습니다.';
    }
  }

  Future<void> _togglePlayback() async {
    if (_isFinished) {
      _resetMeditation();
    }

    if (_isPlaying) {
      await _audioPlayer.pause();
      _pauseTimer();
      if (mounted) {
        setState(() {
          _isPlaying = false;
        });
      }
    } else {
      // 재생 시작 시 마지막 1분(호흡 시간)이 아닐 때만 소리가 흐르도록 제어
      if (_remainingSeconds > 60) {
        String? audioPath = _audioFiles[_selectedEnvironment];
        if (audioPath != null) {
          await _audioPlayer.play(AssetSource(audioPath));
        }
      }
      _startTimer();
      if (mounted) {
        setState(() {
          _isPlaying = true;
        });
      }
    }
  }

  Future<void> _selectEnvironment(String environment) async {
    if (_selectedEnvironment != environment) {
      if (mounted) {
        setState(() {
          _selectedEnvironment = environment;
        });
      }
      _resetMeditation();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff2f4f6),
      appBar: AppBar(
        backgroundColor: const Color(0xfff2f4f6),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xff4e5968)),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          '명상하고 안정 찾기',
          style: TextStyle(
            color: Color(0xff191f28),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: const Color(0xffe8f3ff),
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.info_outline_rounded, color: Color(0xff3182f6)),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '원하는 명상 환경을 선택하고 소리에 집중하며 편안하게 호흡해 보세요.',
                          style: TextStyle(
                            color: Color(0xff1b64da),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  '명상 환경 선택하기',
                  style: TextStyle(
                    color: Color(0xff191f28),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: _audioFiles.keys.map((env) {
                    bool isSelected = _selectedEnvironment == env;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => _selectEnvironment(env),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4.0),
                          padding: const EdgeInsets.symmetric(vertical: 20.0),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : const Color(0xfff9fafb),
                            borderRadius: BorderRadius.circular(20.0),
                            border: Border.all(
                              color: isSelected ? const Color(0xff3182f6) : const Color(0xffe5e8eb),
                              width: isSelected ? 2.0 : 1.0,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: const Color(0xff3182f6).withOpacity(0.08),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    )
                                  ]
                                : [],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _environmentIcons[env],
                                size: 32,
                                color: isSelected ? const Color(0xff3182f6) : const Color(0xff8b95a1),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                env,
                                style: TextStyle(
                                  color: isSelected ? const Color(0xff3182f6) : const Color(0xff4e5968),
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                '15분',
                                style: TextStyle(
                                  color: Color(0xff8b95a1),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 48),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _isPlaying 
                            ? (_remainingSeconds > 60 
                                ? '지금은 [$_currentSet세트] $_selectedEnvironment 소리 재생 중' 
                                : '지금은 [$_currentSet세트] 호흡 시간 (소리 일시정지)')
                            : (_isFinished ? '명상 완료' : '명상 진행 전'),
                        style: TextStyle(
                          color: _isPlaying ? const Color(0xff191f28) : const Color(0xff8b95a1),
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _getPhaseInstruction(_remainingSeconds),
                        style: const TextStyle(
                          color: Color(0xff4e5968),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '진행도: $_currentSet / 3 세트',
                        style: const TextStyle(
                          color: Color(0xff8b95a1),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        _formatDuration(_remainingSeconds),
                        style: const TextStyle(
                          color: Color(0xff191f28),
                          fontSize: 54,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // 15분 명상이 완벽하게 끝났을 때만 노출되는 다시 플레이(리셋) 버튼
                          if (_isFinished)
                            GestureDetector(
                              onTap: _resetMeditation,
                              child: Container(
                                margin: const EdgeInsets.only(right: 24),
                                width: 56,
                                height: 56,
                                decoration: const BoxDecoration(
                                  color: Color(0xffe5e8eb),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.refresh_rounded,
                                  size: 26,
                                  color: Color(0xff4e5968),
                                ),
                              ),
                            ),
                          // 재생 / 일시정지 버튼
                          GestureDetector(
                            onTap: _togglePlayback,
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: const Color(0xff3182f6),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xff3182f6).withOpacity(0.24),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Icon(
                                _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                size: 40,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}