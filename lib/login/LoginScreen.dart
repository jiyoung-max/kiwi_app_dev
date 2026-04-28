import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _pwController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
              const SizedBox(height: 80),
              Image.asset('assets/images/kiwi.png', height: 120),
              const SizedBox(height: 20),
              const Text(
                "KIWI",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3467A5),
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 60),
              _buildTextField(_idController, "아이디", false),
              const SizedBox(height: 16),
              _buildTextField(_pwController, "비밀번호", true),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  // 로그인 성공 시 감정 점수 선택 화면으로 이동
                  // pushReplacementNamed를 써서 로그인 화면을 히스토리에서 제거합니다.
                  Navigator.pushReplacementNamed(context, '/dailyMood');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3467A5),
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  "로그인",
                  style: TextStyle(
                    fontSize: 18, 
                    color: Colors.white, 
                    fontWeight: FontWeight.bold
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildTextButton("회원가입", () {}),
                  _buildDivider(),
                  _buildTextButton("아이디 찾기", () {}),
                  _buildDivider(),
                  _buildTextButton("비밀번호 찾기", () {}),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, bool isObscure) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F6),
        borderRadius: BorderRadius.circular(15),
      ),
      child: TextField(
        controller: controller,
        obscureText: isObscure,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildTextButton(String label, VoidCallback onPressed) {
    return TextButton(
      onPressed: onPressed,
      child: Text(
        label,
        style: const TextStyle(color: Colors.grey, fontSize: 13),
      ),
    );
  }

  Widget _buildDivider() {
    return const Text(
      "|",
      style: TextStyle(color: Color(0xFFEEEEEE)),
    );
  }
}