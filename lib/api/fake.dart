/*import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "https://kiwi-server-375g.onrender.com";
  static String? _token;

  Map<String, String> _getHeaders() {
    return {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  // 회원가입 (이전 성공 버전으로 원복)
  Future<bool> signup(String email, String password, String nickname) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/accounts/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'nickname': nickname,
        }),
      );
      // 서버가 성공(200, 201)을 보내는지 바로 확인할 수 있게 출력 추가
      print("회원가입 응답 코드: ${response.statusCode}");
      print("회원가입 응답 본문: ${response.body}");
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Signup error: $e");
      return false;
    }
  }

  // 로그인 (응답 구조 수정 유지)
  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/accounts/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        _token = data['accessToken'] ?? data['data']?['accessToken'];
        return true;
      }
      return false;
    } catch (e) { return false; }
  }

  // 기록(Record) 생성
  Future<int?> createRecord(String date, int moodScore) async {
    try {
      final response = await http.post(Uri.parse('$baseUrl/api/records'), headers: _getHeaders(),
          body: jsonEncode({'recordDate': date, 'moodScore': moodScore}));
      return (response.statusCode == 200 || response.statusCode == 201) ? jsonDecode(response.body)['data']['recordId'] : null;
    } catch (e) { return null; }
  }

  // 일기(Diary) 생성
  Future<int?> createDiary(int recordId, String title, String content) async {
    try {
      final response = await http.post(Uri.parse('$baseUrl/api/diaries'), headers: _getHeaders(),
          body: jsonEncode({'recordId': recordId, 'title': title, 'content': content}));
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return data['data']?['diaryId'] ?? 0;
      }
      return null;
    } catch (e) { return null; }
  }
}*/