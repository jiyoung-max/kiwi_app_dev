import 'package:flutter/material.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0), // 좌우 여백
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // 왼쪽 정렬
          children: [
            const SizedBox(height: 100), // 상단 여백
            const Text(
              "이메일로\n시작하기", // 토스 스타일의 큰 제목
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, height: 1.4),
            ),
            const SizedBox(height: 40),
            
            // 이메일 입력창
            const TextField(
              decoration: InputDecoration(
                hintText: "이메일 주소를 입력해주세요",
                border: UnderlineInputBorder(), // 아래 줄만 있는 스타일
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue, width: 2),
                ),
              ),
            ),
            const Spacer(), // 버튼을 아래로 밀어냄
            
            // 다음 버튼 (둥근 스타일)
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  // 클릭 시 다음 화면(감정 점수)으로 이동
                  // Navigator.push(context, MaterialPageRoute(builder: (context) => ScoreScreen()));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: const Text("다음", style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
            const SizedBox(height: 40), // 하단 여백
          ],
        ),
      ),
    );
  }
}