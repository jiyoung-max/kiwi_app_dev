import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../api/api_service.dart';
import '../../api/think_tool_codes.dart';

class MindRestAddScreen extends StatefulWidget {
  const MindRestAddScreen({super.key});

  @override
  State<MindRestAddScreen> createState() => _MindRestAddScreenState();
}

class _MindRestAddScreenState extends State<MindRestAddScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _happyMemoryController = TextEditingController();
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _happyMemoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff2f4f6), // 토스 배경색
      appBar: AppBar(
        backgroundColor: const Color(0xfff2f4f6),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xff4e5968)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          '행복 기억하기',
          style: TextStyle(color: Color(0xff191f28), fontSize: 20, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. 입력 카드
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 💡 상단 제목 입력 칸
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                      child: TextField(
                        controller: _titleController,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff191f28),
                        ),
                        decoration: const InputDecoration(
                          hintText: '제목을 적어주세요',
                          hintStyle: TextStyle(color: Color(0xffb0b8c1), fontSize: 18),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),

                    // 💡 중간 이미지 업로드 영역 (가로로 긴 1.5 비율)
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 240,
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: const Color(0xfff9fafb),
                          borderRadius: BorderRadius.circular(16.0),
                          border: Border.all(color: const Color(0xffe5e8eb), width: 1),
                        ),
                        child: _selectedImage != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(15.0),
                                child: Image.file(_selectedImage!, fit: BoxFit.cover),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_photo_alternate_rounded, size: 48, color: Color(0xffb0b8c1)),
                                  SizedBox(height: 12),
                                  Text(
                                    '행복한 순간의 사진 추가',
                                    style: TextStyle(color: Color(0xff8b95a1), fontSize: 14, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                      ),
                    ),

                    // 💡 하단 내용 입력 칸
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: TextField(
                        controller: _happyMemoryController,
                        maxLines: null,
                        minLines: 5,
                        style: const TextStyle(color: Color(0xff191f28), fontSize: 15, height: 1.6),
                        decoration: const InputDecoration(
                          hintText: '그때 어떤 일이 있었나요?\n느꼈던 감정이나 기억을 자유롭게 적어주세요.',
                          hintStyle: TextStyle(color: Color(0xffb0b8c1), fontSize: 14),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // 2. 저장하기 버튼
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () async {
                    final navigator = Navigator.of(context);
                    final messenger = ScaffoldMessenger.of(context);
                    if (_titleController.text.trim().isEmpty || _happyMemoryController.text.trim().isEmpty) {
                      messenger.showSnackBar(const SnackBar(content: Text('제목과 내용을 모두 입력해주세요.')));
                      return;
                    }

                    final success = await ApiService().saveThinkingToolTextAnswers(
                      toolCode: ThinkToolCodes.calmMind,
                      textAnswers: [_titleController.text, _happyMemoryController.text],
                    );

                    if (!context.mounted) return;
                    if (!success) {
                      messenger.showSnackBar(
                        const SnackBar(content: Text('저장에 실패했습니다. 다시 시도해 주세요.')),
                      );
                      return;
                    }

                    messenger.showSnackBar(
                      const SnackBar(content: Text('행복한 기억이 저장되었습니다.')),
                    );
                    navigator.pop(true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff3182f6), // 토스 블루
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                    elevation: 0,
                  ),
                  child: const Text(
                    '저장하기',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}