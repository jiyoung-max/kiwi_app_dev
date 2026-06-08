import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../basicprocess/daily_flow_actions.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _idController = TextEditingController();
  final _pwController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
              const SizedBox(height: 100),
              const Text("KIWI", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF3467A5))),
              const SizedBox(height: 60),
              _buildField(_idController, "이메일 아이디", false),
              const SizedBox(height: 16),
              _buildField(_pwController, "비밀번호", true),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () async {
                  final navigator = Navigator.of(context);
                  final messenger = ScaffoldMessenger.of(context);
                  final success = await ApiService().login(_idController.text, _pwController.text);
                  if (!mounted) return;
                  if (success) {
                    final showDailyFlow = await shouldShowDailyFlow();
                    if (!mounted) return;
                    if (showDailyFlow) {
                      await startDailyFlow(context);
                    } else {
                      navigator.pushReplacementNamed('/main');
                    }
                  } else {
                    messenger.showSnackBar(const SnackBar(content: Text("로그인 실패: 아이디/비번 확인")));
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3467A5), minimumSize: const Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                child: const Text("로그인", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              TextButton(onPressed: () => Navigator.pushNamed(context, '/signup'), child: const Text("회원가입")),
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