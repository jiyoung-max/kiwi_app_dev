import 'package:flutter/material.dart';
import '../theme/kiwi_theme.dart';

class AuthLandingScreen extends StatefulWidget {
  const AuthLandingScreen({Key? key}) : super(key: key);

  @override
  _AuthLandingScreenState createState() => _AuthLandingScreenState();
}

class _AuthLandingScreenState extends State<AuthLandingScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KiwiColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),
              Image.asset('assets/images/kiwi.png', height: 160),
              const SizedBox(height: 20),
              const Text(
                "KIWI",
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: KiwiColors.primary,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                '당신의 마음을 돌보는 가장 쉬운 방법',
                style: TextStyle(fontSize: 16, color: KiwiColors.textHint),
              ),
              const Spacer(flex: 2),
              KiwiPrimaryButton(
                label: '로그인',
                onPressed: () => Navigator.pushNamed(context, '/login'),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton(
                  onPressed: () => Navigator.pushNamed(context, '/signup'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: KiwiColors.primary,
                    side: const BorderSide(color: KiwiColors.border),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('회원가입', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                ),
              ),
              const Spacer(flex: 1),
            ],
          ),
        ),
      ),
    );
  }
}