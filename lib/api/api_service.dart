import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  static const String baseUrl = "https://kiwi-server-375g.onrender.com";
  static String? _token;
  static String? _refreshToken; 

  Map<String, String> _getHeaders() {
    return {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  // ★ 외부 화면(ListScreen 등)에서 인증 헤더를 안전하게 공유받기 위한 메소드
  Map<String, String> getHeadersForExternal() {
    return _getHeaders();
  }

  // 1. 회원가입 (보존)
  Future<bool> signup(String email, String password, String nickname) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/accounts/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password, 'nickname': nickname}),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) { return false; }
  }

  // 2. 로그인 (보존)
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
        _refreshToken = data['refreshToken'] ?? data['data']?['refreshToken'];
        return true;
      }
      return false;
    } catch (e) { return false; }
  }

  // 3. 토큰 재발급 (보존)
  Future<bool> refreshToken() async {
    if (_refreshToken == null) return false;
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/accounts/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': _refreshToken}),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['data'] != null && data['data']['accessToken'] != null) {
          _token = data['data']['accessToken'];
          return true;
        }
      }
      return false;
    } catch (e) { return false; }
  }

  // 4. 기록(Record) 생성 (보존)
  Future<Map<String, dynamic>> createRecord(String date, int moodScore) async {
    try {
      final response = await http.post(
          Uri.parse('$baseUrl/api/records'), 
          headers: _getHeaders(),
          body: jsonEncode({'recordDate': date, 'moodScore': moodScore})
      );
      
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'recordId': data['data']['recordId']};
      } else {
        return {'success': false, 'code': response.statusCode, 'message': data['message']};
      }
    } catch (e) { 
      return {'success': false, 'code': 500}; 
    }
  }

  // 4-2. 날짜별 하루 기록 조회 (보존)
  Future<int?> getRecordByDate(String date) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/records/$date'),
        headers: _getHeaders(),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['data'] != null && data['data']['recordId'] != null) {
          return int.tryParse(data['data']['recordId'].toString());
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // 5. 일기(Diary) 생성 (에러 로그 추적 추가)
  Future<int?> createDiary(int recordId, String title, String content) async {
    try {
      print("====== 일기 생성 요청 전송 ======");
      print("요청 바디 데이터: ${jsonEncode({'recordId': recordId, 'title': title, 'content': content})}");

      final response = await http.post(
          Uri.parse('$baseUrl/api/diaries'), 
          headers: _getHeaders(),
          body: jsonEncode({'recordId': recordId, 'title': title, 'content': content})
      );
      
      print("일기 생성 서버 응답 코드: ${response.statusCode}");
      print("일기 생성 서버 응답 본문: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return data['data']?['diaryId'] ?? 0;
      }
      return null;
    } catch (e) { 
      print("일기 생성 통신 중 예외 발생: $e");
      return null; 
    }
  }
}