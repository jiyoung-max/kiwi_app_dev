import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/local_date.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  static const String baseUrl = "https://api.kiwi-server.uk";
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static String? _token;
  static String? _refreshToken;

  Map<String, String> _getHeaders() {
    return {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  Map<String, String> getHeadersForExternal() => _getHeaders();

  String _today() => localToday();

  Future<http.Response> _authorizedRequest(
    Future<http.Response> Function() request, {
    bool retryOnUnauthorized = true,
  }) async {
    final response = await request();
    if (response.statusCode == 401 && retryOnUnauthorized && await refreshToken()) {
      return _authorizedRequest(request, retryOnUnauthorized: false);
    }
    return response;
  }

  Map<String, dynamic>? _parseDataMap(http.Response response) {
    if (response.statusCode != 200) return null;
    final body = jsonDecode(response.body);
    if (body['data'] is Map) {
      return Map<String, dynamic>.from(body['data']);
    }
    return null;
  }

  List<Map<String, dynamic>> _parseDataList(http.Response response) {
    if (response.statusCode != 200) return [];
    final body = jsonDecode(response.body);
    final data = body['data'];
    if (data is List) {
      return data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return [];
  }

  List<Map<String, dynamic>> _parsePageContent(http.Response response) {
    if (response.statusCode != 200) return [];
    final body = jsonDecode(response.body);
    final content = body['data']?['content'];
    if (content is List) {
      return content.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return [];
  }

  // ── Account ──
  Future<bool> signup(String email, String password, String nickname) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/accounts/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password, 'nickname': nickname}),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/accounts/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _token = data['accessToken'] ?? data['data']?['accessToken'];
        _refreshToken = data['refreshToken'] ?? data['data']?['refreshToken'];
        await _persistSession();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> refreshToken() async {
    if (_refreshToken == null) return false;
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/accounts/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': _refreshToken}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final newAccess = data['data']?['accessToken'] ?? data['accessToken'];
        final newRefresh = data['data']?['refreshToken'] ?? data['refreshToken'];
        if (newAccess != null) {
          _token = newAccess.toString();
          if (newRefresh != null) {
            _refreshToken = newRefresh.toString();
          }
          await _persistSession();
          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> _persistSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (_token != null) {
      await prefs.setString(_accessTokenKey, _token!);
    } else {
      await prefs.remove(_accessTokenKey);
    }
    if (_refreshToken != null) {
      await prefs.setString(_refreshTokenKey, _refreshToken!);
    } else {
      await prefs.remove(_refreshTokenKey);
    }
  }

  Future<bool> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_accessTokenKey);
    _refreshToken = prefs.getString(_refreshTokenKey);
    return _token != null || _refreshToken != null;
  }

  Future<bool> restoreSession() async {
    if (!await loadSession()) return false;

    if (await getMyInfo() != null) return true;

    if (_refreshToken != null && await refreshToken()) {
      return await getMyInfo() != null;
    }

    await clearSession();
    return false;
  }

  int? _parseRecordId(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  Future<void> clearSession() async {
    _token = null;
    _refreshToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
  }

  Future<bool> logout() async {
    try {
      final response = await _authorizedRequest(() => http.post(
        Uri.parse('$baseUrl/api/accounts/logout'),
        headers: _getHeaders(),
      ));
      await clearSession();
      return response.statusCode == 200;
    } catch (e) {
      await clearSession();
      return false;
    }
  }

  // ── Record ──
  Future<Map<String, dynamic>> createRecord(String date, int moodScore) async {
    try {
      final response = await _authorizedRequest(() => http.post(
        Uri.parse('$baseUrl/api/records'),
        headers: _getHeaders(),
        body: jsonEncode({'recordDate': date, 'moodScore': moodScore}),
      ));
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final recordId = data['data']?['recordId'] ?? data['recordId'];
        return {'success': true, 'recordId': recordId};
      }
      return {'success': false, 'code': response.statusCode, 'message': data['message']};
    } catch (e) {
      return {'success': false, 'code': 500};
    }
  }

  Future<int?> getRecordByDate(String date) async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/records/$date'),
        headers: _getHeaders(),
      ));
      final data = _parseDataMap(response);
      if (data?['recordId'] != null) {
        return int.tryParse(data!['recordId'].toString());
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getRecordByDateDetail(String date) async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/records/$date'),
        headers: _getHeaders(),
      ));
      return _parseDataMap(response);
    } catch (e) {
      return null;
    }
  }

  Future<bool> updateMoodScore(String date, int moodScore) async {
    try {
      final response = await _authorizedRequest(() => http.patch(
        Uri.parse('$baseUrl/api/records/$date'),
        headers: _getHeaders(),
        body: jsonEncode({'moodScore': moodScore}),
      ));
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getMonthlyRecords(int year, int month) async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/records?year=$year&month=$month'),
        headers: _getHeaders(),
      ));
      if (response.statusCode != 200) return [];
      final body = jsonDecode(response.body);
      final records = body['data']?['records'];
      if (records is List) {
        return records.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> getRecordDetail(int recordId) async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/records/detail/$recordId'),
        headers: _getHeaders(),
      ));
      return _parseDataMap(response);
    } catch (e) {
      return null;
    }
  }

  Future<bool> hasTodayDiary() async {
    final today = _today();
    final recordId = await getRecordByDate(today);
    if (recordId == null) return false;

    final diary = await getDiaryByRecord(recordId);
    if (diary == null) return false;

    final title = diary['title']?.toString().trim() ?? '';
    final content = diary['content']?.toString().trim() ?? '';
    return title.isNotEmpty && content.isNotEmpty;
  }

  Future<int?> ensureTodayRecord(int moodScore) async {
    final today = _today();

    var recordId = await getRecordByDate(today);
    if (recordId != null) {
      await updateMoodScore(today, moodScore);
      return recordId;
    }

    final result = await createRecord(today, moodScore);
    if (result['success'] == true) {
      recordId = _parseRecordId(result['recordId']);
      if (recordId != null) return recordId;
    }

    if (result['code'] == 409) {
      recordId = await getRecordByDate(today);
      if (recordId != null) {
        await updateMoodScore(today, moodScore);
      }
      return recordId;
    }

    return getRecordByDate(today);
  }

  // ── Diary ──
  Future<List<Map<String, dynamic>>> getMyDiaries({int page = 0, int size = 50}) async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/diaries?page=$page&size=$size'),
        headers: _getHeaders(),
      ));
      return _parsePageContent(response);
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> getDiaryByRecord(int recordId) async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/diaries/records/$recordId'),
        headers: _getHeaders(),
      ));
      return _parseDataMap(response);
    } catch (e) {
      return null;
    }
  }

  Future<int?> createDiary(int recordId, String title, String content) async {
    try {
      final response = await _authorizedRequest(() => http.post(
        Uri.parse('$baseUrl/api/diaries'),
        headers: _getHeaders(),
        body: jsonEncode({'recordId': recordId, 'title': title, 'content': content}),
      ));
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return data['data']?['diaryId'] ?? 0;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> updateDiary(int recordId, String title, String content) async {
    try {
      final response = await _authorizedRequest(() => http.patch(
        Uri.parse('$baseUrl/api/diaries/records/$recordId'),
        headers: _getHeaders(),
        body: jsonEncode({'title': title, 'content': content}),
      ));
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteDiary(int recordId) async {
    try {
      final response = await _authorizedRequest(() => http.delete(
        Uri.parse('$baseUrl/api/diaries/records/$recordId'),
        headers: _getHeaders(),
      ));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> saveDiaryForRecord(int recordId, String title, String content) async {
    final existing = await getDiaryByRecord(recordId);
    if (existing != null) {
      return updateDiary(recordId, title, content);
    }
    return (await createDiary(recordId, title, content)) != null;
  }

  // ── Keyword ──
  Future<List<Map<String, dynamic>>> getMyKeywords() async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/keywords'),
        headers: _getHeaders(),
      ));
      return _parseDataList(response);
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> createKeyword(String name) async {
    try {
      final response = await _authorizedRequest(() => http.post(
        Uri.parse('$baseUrl/api/keywords'),
        headers: _getHeaders(),
        body: jsonEncode({'name': name}),
      ));
      return _parseDataMap(response);
    } catch (e) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getRecordKeywords(int recordId) async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/records/$recordId/keywords'),
        headers: _getHeaders(),
      ));
      return _parseDataList(response);
    } catch (e) {
      return [];
    }
  }

  Future<bool> replaceRecordKeywords(int recordId, List<int> keywordIds) async {
    try {
      final response = await _authorizedRequest(() => http.put(
        Uri.parse('$baseUrl/api/records/$recordId/keywords'),
        headers: _getHeaders(),
        body: jsonEncode({'keywordIds': keywordIds}),
      ));
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  // ── Thinking Tool ──
  Future<List<Map<String, dynamic>>> getThinkingToolTags() async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/thinking-tools/tags'),
        headers: _getHeaders(),
      ));
      return _parseDataList(response);
    } catch (e) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getThinkingToolQuestions(String toolCode) async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/thinking-tools/questions?toolCode=$toolCode'),
        headers: _getHeaders(),
      ));
      return _parseDataList(response);
    } catch (e) {
      return [];
    }
  }

  Future<bool> createThinkingToolSession(
    int recordId, {
    required String toolCode,
    required int tagId,
    required int beforeEmotionScore,
    required int afterEmotionScore,
    required List<Map<String, dynamic>> answers,
  }) async {
    try {
      final response = await _authorizedRequest(() => http.post(
        Uri.parse('$baseUrl/api/thinking-tools/records/$recordId'),
        headers: _getHeaders(),
        body: jsonEncode({
          'toolCode': toolCode,
          'tagId': tagId,
          'beforeEmotionScore': beforeEmotionScore,
          'afterEmotionScore': afterEmotionScore,
          'answers': answers,
        }),
      ));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> saveThinkingToolTextAnswers({
    required String toolCode,
    required List<String> textAnswers,
    int beforeEmotionScore = 5,
    int afterEmotionScore = 5,
  }) async {
    final recordId = await ensureTodayRecord(beforeEmotionScore);
    if (recordId == null) return false;

    final tags = await getThinkingToolTags();
    if (tags.isEmpty) return false;
    final tagId = tags.first['tagId'];
    if (tagId == null) return false;

    final questions = await getThinkingToolQuestions(toolCode);
    if (questions.isEmpty) return false;

    final answers = <Map<String, dynamic>>[];
    for (var i = 0; i < questions.length; i++) {
      final question = questions[i];
      final text = i < textAnswers.length ? textAnswers[i].trim() : '';
      if (text.isEmpty) continue;
      answers.add({
        'questionId': question['questionId'],
        'answerText': text,
      });
    }
    if (answers.isEmpty) return false;

    return createThinkingToolSession(
      recordId,
      toolCode: toolCode,
      tagId: int.parse(tagId.toString()),
      beforeEmotionScore: beforeEmotionScore,
      afterEmotionScore: afterEmotionScore,
      answers: answers,
    );
  }

  // ── Report ──
  Future<Map<String, dynamic>?> getReportDashboard(String from, String to) async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/reports/dashboard?from=$from&to=$to'),
        headers: _getHeaders(),
      ));
      return _parseDataMap(response);
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getEmotionTrend(String from, String to) async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/reports/emotions?from=$from&to=$to'),
        headers: _getHeaders(),
      ));
      return _parseDataMap(response);
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getKeywordReport(String from, String to, {int limit = 5}) async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/reports/keywords?from=$from&to=$to&limit=$limit'),
        headers: _getHeaders(),
      ));
      return _parseDataMap(response);
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getThinkingToolReport(String from, String to) async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/reports/thinking-tool?from=$from&to=$to'),
        headers: _getHeaders(),
      ));
      return _parseDataMap(response);
    } catch (e) {
      return null;
    }
  }

  // ── Report Alert ──
  Future<List<Map<String, dynamic>>> getReportAlerts({int page = 0, int size = 20}) async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/report-alerts?page=$page&size=$size'),
        headers: _getHeaders(),
      ));
      return _parsePageContent(response);
    } catch (e) {
      return [];
    }
  }

  Future<int> getUnreadReportAlertCount() async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/report-alerts/unread-count'),
        headers: _getHeaders(),
      ));
      final data = _parseDataMap(response);
      return data?['unreadCount'] ?? 0;
    } catch (e) {
      return 0;
    }
  }

  // ── User ──
  Future<Map<String, dynamic>?> getMyInfo() async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/users/me'),
        headers: _getHeaders(),
      ));
      return _parseDataMap(response);
    } catch (e) {
      return null;
    }
  }

  // ── Store / Items ──
  Future<List<Map<String, dynamic>>> getItemCategories() async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/item-categories'),
        headers: _getHeaders(),
      ));
      return _parseDataList(response);
    } catch (e) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getItems({int page = 0, int size = 50, int? categoryId}) async {
    try {
      var url = '$baseUrl/api/items?page=$page&size=$size';
      if (categoryId != null) url += '&categoryId=$categoryId';
      final response = await _authorizedRequest(() => http.get(
        Uri.parse(url),
        headers: _getHeaders(),
      ));
      return _parsePageContent(response);
    } catch (e) {
      return [];
    }
  }

  Future<bool> purchaseItem(int itemId) async {
    try {
      final response = await _authorizedRequest(() => http.post(
        Uri.parse('$baseUrl/api/items/$itemId/purchase'),
        headers: _getHeaders(),
      ));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getOwnedItems({int page = 0, int size = 50}) async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/users/me/items?page=$page&size=$size'),
        headers: _getHeaders(),
      ));
      return _parsePageContent(response);
    } catch (e) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getEquippedItems() async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/users/me/equipped-items'),
        headers: _getHeaders(),
      ));
      return _parseDataList(response);
    } catch (e) {
      return [];
    }
  }

  Future<bool> equipItem(int categoryId, int itemId) async {
    try {
      final response = await _authorizedRequest(() => http.put(
        Uri.parse('$baseUrl/api/users/me/equipped-items/$categoryId'),
        headers: _getHeaders(),
        body: jsonEncode({'itemId': itemId}),
      ));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
