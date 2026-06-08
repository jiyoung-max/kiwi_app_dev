import 'package:flutter/material.dart';
import '../api/api_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({Key? key}) : super(key: key);
  @override
  _SignupScreenState createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _idController = TextEditingController();
  final _pwController = TextEditingController();
  final _pwConfirmController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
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
                  final navigator = Navigator.of(context);
                  final messenger = ScaffoldMessenger.of(context);
                  if (_pwController.text != _pwConfirmController.text) {
                    messenger.showSnackBar(const SnackBar(content: Text("비밀번호가 일치하지 않습니다.")));
                    return;
                  }
                  final success = await ApiService().signup(_idController.text, _pwController.text, _nameController.text);
                  if (!mounted) return;
                  if (success) {
                    navigator.pushNamedAndRemoveUntil('/login', (route) => false);
                  } else {
                    messenger.showSnackBar(const SnackBar(content: Text("회원가입 실패")));
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3467A5), minimumSize: const Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                child: const Text("가입 완료", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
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