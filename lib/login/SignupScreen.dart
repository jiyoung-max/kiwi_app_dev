import 'package:flutter/material.dart';
import 'package:kiwi_app/api/api_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({Key? key}) : super(key: key);
  @override
  _SignupScreenState createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _pwController = TextEditingController();
  final TextEditingController _pwConfirmController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text("회원가입", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF3467A5))),
              const SizedBox(height: 40),
              _buildField(_nameController, "이름(닉네임)", false),
              const SizedBox(height: 16),
              _buildField(_idController, "이메일 아이디", false),
              const SizedBox(height: 16),
              _buildField(_pwController, "비밀번호", true),
              const SizedBox(height: 16),
              _buildField(_pwConfirmController, "비밀번호 확인", true),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () async {
                  if (_pwController.text != _pwConfirmController.text) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("비밀번호가 일치하지 않습니다.")));
                    return;
                  }
                  bool success = await ApiService().signup(_idController.text, _pwController.text, _nameController.text);
                  if (success) {
                    if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                  } else {
                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("회원가입 실패 (이미 가입된 이메일일 수 있습니다)")));
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3467A5), minimumSize: const Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                child: const Text("가입 완료", style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController controller, String hint, bool obscure) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFF2F4F6), borderRadius: BorderRadius.circular(15)),
      child: TextField(controller: controller, obscureText: obscure, decoration: InputDecoration(hintText: hint, contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18), border: InputBorder.none)),
    );
  }
}