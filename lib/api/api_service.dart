import 'dart:convert';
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

  Future<bool> signup(String email, String password, String nickname) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/accounts/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'nickname': nickname,
      }),
    );
    return response.statusCode == 200 || response.statusCode == 201;
  }

  Future<bool> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/accounts/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _token = data['data']?['token'] ?? data['token'];
      return true;
    }
    return false;
  }

  Future<List<dynamic>> getDiaries() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/diaries'),
        headers: _getHeaders(),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data']['content'];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<int?> createRecord(String date, int moodScore) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/records'),
        headers: _getHeaders(),
        body: jsonEncode({
          'recordDate': date,
          'moodScore': moodScore,
        }),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data']['recordId'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> saveDiary(int recordId, String title, String content) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/diaries'),
        headers: _getHeaders(),
        body: jsonEncode({
          'recordId': recordId,
          'title': title,
          'content': content,
        }),
      );
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}