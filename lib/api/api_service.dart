import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/local_date.dart';
import 'think_tool_codes.dart';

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
    await loadSession();
    final response = await request();
    final shouldRetry = retryOnUnauthorized &&
        (response.statusCode == 401 || response.statusCode == 403);
    if (shouldRetry && await refreshToken()) {
      return _authorizedRequest(request, retryOnUnauthorized: false);
    }
    return response;
  }

  Map<String, dynamic>? _parseJsonBody(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return null;
  }

  bool _isApiSuccess(http.Response response, Map<String, dynamic>? body) {
    if (response.statusCode != 200 && response.statusCode != 201) return false;
    if (body == null) return false;
    if (body.containsKey('success')) return body['success'] == true;
    return true;
  }

  Map<String, dynamic>? _parseDataMap(http.Response response) {
    final body = _parseJsonBody(response);
    if (!_isApiSuccess(response, body)) return null;
    final data = body!['data'];
    if (data is Map) return Map<String, dynamic>.from(data);
    return null;
  }

  int? _extractRecordIdFromBody(Map<String, dynamic>? body) {
    if (body == null) return null;
    final data = body['data'];
    if (data is Map) {
      return _parseRecordId(data['recordId'] ?? data['id']);
    }
    return _parseRecordId(body['recordId'] ?? body['id']);
  }

  void _debugApi(String label, http.Response response) {
    if (!kDebugMode) return;
    final body = _parseJsonBody(response);
    debugPrint(
      '[Api] $label status=${response.statusCode} '
      'success=${body?['success']} error=${body?['errorCode']} '
      'message=${body?['message']}',
    );
  }

  List<Map<String, dynamic>> _parseDataList(http.Response response) {
    final body = _parseJsonBody(response);
    if (!_isApiSuccess(response, body)) return [];
    final data = body!['data'];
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
  String _apiErrorMessage(Map<String, dynamic>? body, String fallback) {
    final message = body?['message']?.toString().trim();
    if (message != null && message.isNotEmpty) return message;
    return fallback;
  }

  Future<({bool success, String message})> signup(
    String email,
    String password,
    String nickname,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/accounts/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password, 'nickname': nickname}),
      );
      final body = _parseJsonBody(response);
      if (_isApiSuccess(response, body)) {
        return (success: true, message: '');
      }
      return (
        success: false,
        message: _apiErrorMessage(body, '회원가입에 실패했습니다.'),
      );
    } catch (e) {
      return (success: false, message: '회원가입 중 오류가 발생했습니다.');
    }
  }

  Future<({bool success, String message})> sendVerificationEmail(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/accounts/email/send-verification'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );
      final body = _parseJsonBody(response);
      if (_isApiSuccess(response, body)) {
        return (success: true, message: '');
      }
      return (
        success: false,
        message: _apiErrorMessage(body, '인증 코드 발송에 실패했습니다.'),
      );
    } catch (e) {
      return (success: false, message: '인증 코드 발송 중 오류가 발생했습니다.');
    }
  }

  Future<({bool success, String message})> verifyEmailCode(
    String email,
    String code,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/accounts/email/verify'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'code': code.trim()}),
      );
      final body = _parseJsonBody(response);
      if (_isApiSuccess(response, body)) {
        return (success: true, message: '');
      }
      return (
        success: false,
        message: _apiErrorMessage(body, '인증 코드가 올바르지 않습니다.'),
      );
    } catch (e) {
      return (success: false, message: '이메일 인증 중 오류가 발생했습니다.');
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/accounts/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      final body = _parseJsonBody(response);
      if (!_isApiSuccess(response, body)) return false;

      final data = body!['data'];
      final loginData = data is Map ? Map<String, dynamic>.from(data) : body;
      final access = loginData['accessToken']?.toString();
      final refresh = loginData['refreshToken']?.toString();
      if (access == null || access.isEmpty) return false;

      _token = access;
      _refreshToken = refresh;
      await _persistSession();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> hasLocalSession() async {
    await loadSession();
    return (_token != null && _token!.isNotEmpty) ||
        (_refreshToken != null && _refreshToken!.isNotEmpty);
  }

  Future<bool> refreshToken() async {
    await loadSession();
    if (_refreshToken == null || _refreshToken!.isEmpty) return false;
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/accounts/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': _refreshToken}),
      );
      final body = _parseJsonBody(response);
      if (!_isApiSuccess(response, body)) return false;

      final data = body!['data'];
      final tokenData = data is Map ? Map<String, dynamic>.from(data) : body;
      final newAccess = tokenData['accessToken']?.toString();
      if (newAccess == null || newAccess.isEmpty) return false;

      _token = newAccess;
      final newRefresh = tokenData['refreshToken']?.toString();
      if (newRefresh != null && newRefresh.isNotEmpty) {
        _refreshToken = newRefresh;
      }
      await _persistSession();
      return true;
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

  Future<bool> isAuthenticated() async {
    if (!await loadSession()) return false;
    if (await getMyInfo() != null) return true;
    if (_refreshToken != null && await refreshToken()) {
      return await getMyInfo() != null;
    }
    return false;
  }

  Future<bool> restoreSession() async {
    final ok = await isAuthenticated();
    if (!ok) await clearSession();
    return ok;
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
      _debugApi('createRecord', response);
      final body = _parseJsonBody(response);
      final recordId = _extractRecordIdFromBody(body);
      if (recordId != null) {
        return {'success': true, 'recordId': recordId};
      }
      if (_isApiSuccess(response, body)) {
        return {'success': true, 'recordId': recordId};
      }
      return {
        'success': false,
        'code': response.statusCode,
        'message': body?['message'],
        'errorCode': body?['errorCode'],
      };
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
      _debugApi('getRecordByDate($date)', response);
      if (response.statusCode == 404) return null;
      final body = _parseJsonBody(response);
      final recordId = _extractRecordIdFromBody(body);
      if (recordId != null) return recordId;
      if (body != null && _isApiSuccess(response, body)) return null;
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<int?> _findTodayRecordId() async {
    final today = _today();

    var recordId = await getRecordByDate(today);
    if (recordId != null) return recordId;

    final detail = await getRecordByDateDetail(today);
    recordId = _parseRecordId(detail?['recordId'] ?? detail?['id']);
    if (recordId != null) return recordId;

    final now = DateTime.now();
    final monthly = await getMonthlyRecords(now.year, now.month);
    for (final item in monthly) {
      final dateStr = item['recordDate']?.toString() ?? '';
      if (!dateStr.startsWith(today)) continue;
      recordId = _parseRecordId(item['recordId'] ?? item['id']);
      if (recordId != null) return recordId;
    }
    return null;
  }

  Future<Map<String, dynamic>?> getRecordByDateDetail(String date) async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/records/$date'),
        headers: _getHeaders(),
      ));
      if (response.statusCode == 404) return null;
      final body = _parseJsonBody(response);
      if (body == null) return null;
      final data = body['data'];
      if (data is Map) return Map<String, dynamic>.from(data);
      return null;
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
      if (response.statusCode == 204) return true;
      final body = _parseJsonBody(response);
      return _isApiSuccess(response, body);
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
      final body = _parseJsonBody(response);
      if (!_isApiSuccess(response, body)) return [];
      final records = body!['data']?['records'];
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

  bool _diaryIsComplete(Map<String, dynamic> diary) {
    final title = diary['title']?.toString().trim() ?? '';
    final content = diary['content']?.toString().trim() ?? '';
    return title.isNotEmpty && content.isNotEmpty;
  }

  Future<bool> hasTodayDiary() async {
    final today = _today();
    final record = await getRecordByDateDetail(today);
    if (record == null) return false;

    final recordDate = record['recordDate']?.toString() ?? '';
    if (!recordDate.startsWith(today)) return false;

    final embedded = record['diary'];
    if (embedded is Map) {
      final diary = Map<String, dynamic>.from(embedded);
      if (_diaryIsComplete(diary)) return true;
    }

    final recordId = _parseRecordId(record['recordId'] ?? record['id']);
    if (recordId == null) return false;

    final diary = await getDiaryByRecord(recordId);
    if (diary == null) return false;
    return _diaryIsComplete(diary);
  }

  Future<int?> ensureTodayRecord(int moodScore) async {
    final today = _today();

    var recordId = await _findTodayRecordId();
    if (recordId != null) {
      await updateMoodScore(today, moodScore);
      return recordId;
    }

    final created = await createRecord(today, moodScore);
    recordId = _parseRecordId(created['recordId']);
    if (recordId != null) {
      await updateMoodScore(today, moodScore);
      return recordId;
    }

    recordId = await _findTodayRecordId();
    if (recordId != null) {
      await updateMoodScore(today, moodScore);
      return recordId;
    }

    if (await updateMoodScore(today, moodScore)) {
      return _findTodayRecordId();
    }
    return null;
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
      if (response.statusCode == 204) return true;
      final body = _parseJsonBody(response);
      return _isApiSuccess(response, body);
    } catch (e) {
      return false;
    }
  }

  Future<int> deleteAllMyDiaries() async {
    final diaries = await getMyDiaries(page: 0, size: 100);
    var deleted = 0;
    final seen = <int>{};
    for (final item in diaries) {
      final recordId = _parseRecordId(item['recordId']);
      if (recordId == null || seen.contains(recordId)) continue;
      seen.add(recordId);
      if (await deleteDiary(recordId)) deleted++;
    }
    return deleted;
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

  Future<Map<String, dynamic>?> findKeywordByName(String name) async {
    final keywords = await getMyKeywords();
    for (final item in keywords) {
      if (item['name']?.toString() == name) return item;
    }
    return null;
  }

  Future<Map<String, dynamic>?> createKeyword(String name) async {
    try {
      final response = await _authorizedRequest(() => http.post(
        Uri.parse('$baseUrl/api/keywords'),
        headers: _getHeaders(),
        body: jsonEncode({'name': name}),
      ));
      final body = _parseJsonBody(response);
      final data = body?['data'];
      if (data is Map) return Map<String, dynamic>.from(data);
      if (_isApiSuccess(response, body) && data is Map) {
        return Map<String, dynamic>.from(data);
      }
      return findKeywordByName(name);
    } catch (e) {
      return findKeywordByName(name);
    }
  }

  Future<Map<String, dynamic>?> findOrCreateKeyword(String name) async {
    final existing = await findKeywordByName(name);
    if (existing != null) return existing;
    return createKeyword(name);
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
      if (response.statusCode == 204) return true;
      final body = _parseJsonBody(response);
      return _isApiSuccess(response, body);
    } catch (e) {
      return false;
    }
  }

  // ── Thinking Tool ──
  List<Map<String, dynamic>> _sortThinkingToolQuestions(
    List<Map<String, dynamic>> questions,
  ) {
    final sorted = List<Map<String, dynamic>>.from(questions);
    sorted.sort((a, b) {
      final aOrder = int.tryParse('${a['displayOrder']}') ?? 0;
      final bOrder = int.tryParse('${b['displayOrder']}') ?? 0;
      return aOrder.compareTo(bOrder);
    });
    return sorted;
  }

  int? _parseQuestionId(dynamic value) {
    if (value == null) return null;
    return int.tryParse(value.toString());
  }

  List<Map<String, dynamic>> _buildThinkingToolSessionAnswers({
    required List<Map<String, dynamic>> questions,
    required Map<int, dynamic> answersByQuestionId,
  }) {
    final sorted = _sortThinkingToolQuestions(questions);
    final answers = <Map<String, dynamic>>[];

    for (final question in sorted) {
      final inputType = question['inputType']?.toString() ?? 'TEXT';
      if (inputType == 'GUIDE' || inputType == 'CHECKBOX') continue;

      final questionId = _parseQuestionId(question['questionId']);
      if (questionId == null) continue;

      final raw = answersByQuestionId[questionId];
      final isRequired = question['isRequired'] == true;

      if (inputType == 'TEXT') {
        final text = raw?.toString().trim() ?? '';
        if (text.isEmpty) {
          if (isRequired) return [];
          continue;
        }
        answers.add({
          'questionId': questionId,
          'answerText': text,
          'answerValue': null,
        });
      } else if (inputType == 'SLIDER') {
        if (raw == null) {
          if (isRequired) return [];
          continue;
        }
        final value = raw is num ? raw.round() : int.tryParse(raw.toString());
        if (value == null) {
          if (isRequired) return [];
          continue;
        }
        answers.add({
          'questionId': questionId,
          'answerText': null,
          'answerValue': value.clamp(0, 100),
        });
      }
    }

    return answers;
  }

  List<Map<String, dynamic>> _buildThinkingToolAnswersFromTextList({
    required List<Map<String, dynamic>> questions,
    required List<String> textAnswers,
  }) {
    final sorted = _sortThinkingToolQuestions(questions);
    final answersByQuestionId = <int, dynamic>{};
    var textIndex = 0;

    for (final question in sorted) {
      final inputType = question['inputType']?.toString() ?? 'TEXT';
      if (inputType != 'TEXT') continue;

      final questionId = _parseQuestionId(question['questionId']);
      if (questionId == null) continue;

      if (textIndex < textAnswers.length) {
        answersByQuestionId[questionId] = textAnswers[textIndex];
      }
      textIndex++;
    }

    return _buildThinkingToolSessionAnswers(
      questions: questions,
      answersByQuestionId: answersByQuestionId,
    );
  }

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
      return _sortThinkingToolQuestions(_parseDataList(response));
    } catch (e) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getThinkingToolSessions(int recordId) async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/thinking-tools/records/$recordId'),
        headers: _getHeaders(),
      ));
      return _parseDataList(response);
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> getThinkingToolSessionDetail(
    int recordId,
    int sessionId,
  ) async {
    try {
      final response = await _authorizedRequest(() => http.get(
        Uri.parse('$baseUrl/api/thinking-tools/records/$recordId/$sessionId'),
        headers: _getHeaders(),
      ));
      return _parseDataMap(response);
    } catch (e) {
      return null;
    }
  }

  Map<String, dynamic> _calmMindDetailToMemory(Map<String, dynamic> detail) {
    final answers = (detail['answers'] as List? ?? [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    final texts = answers
        .where((answer) => (answer['inputType']?.toString() ?? 'TEXT') == 'TEXT')
        .map((answer) => answer['answerText']?.toString() ?? '')
        .where((text) => text.isNotEmpty)
        .toList();

    final createdAt = detail['createdAt']?.toString() ?? '';
    final date = createdAt.length >= 10
        ? createdAt.substring(0, 10).replaceAll('-', '.')
        : _today().replaceAll('-', '.');

    return {
      'image': null,
      'title': texts.isNotEmpty ? texts.first : (detail['tagName']?.toString() ?? '행복한 기억'),
      'content': texts.length > 1 ? texts.sublist(1).join('\n') : '',
      'date': date,
      'sortKey': createdAt.isNotEmpty ? createdAt : date,
    };
  }

  String _formatThinkingToolDate(String? createdAt) {
    if (createdAt == null || createdAt.length < 10) return _today().replaceAll('-', '.');
    return createdAt.substring(0, 10).replaceAll('-', '.');
  }

  String _thinkingToolPreviewFromDetail(Map<String, dynamic> detail) {
    final answers = (detail['answers'] as List? ?? [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    for (final answer in answers) {
      final inputType = answer['inputType']?.toString() ?? 'TEXT';
      if (inputType == 'GUIDE') continue;

      if (inputType == 'TEXT') {
        final text = answer['answerText']?.toString().trim() ?? '';
        if (text.isNotEmpty) return text;
      } else if (inputType == 'SLIDER') {
        final value = answer['answerValue'];
        if (value != null) return '슬라이더 응답: $value';
      }
    }
    return '';
  }

  Future<List<Map<String, dynamic>>> loadAllThinkingToolSessions({int monthCount = 3}) async {
    final items = <Map<String, dynamic>>[];
    final seenSessionIds = <int>{};
    final now = DateTime.now();

    for (var i = 0; i < monthCount; i++) {
      final date = DateTime(now.year, now.month - i, 1);
      final records = await getMonthlyRecords(date.year, date.month);

      for (final record in records) {
        final recordId = _parseRecordId(record['recordId'] ?? record['id']);
        if (recordId == null) continue;

        final sessions = await getThinkingToolSessions(recordId);
        for (final session in sessions) {
          final sessionId = _parseRecordId(session['thinkingToolSessionId']);
          if (sessionId == null || seenSessionIds.contains(sessionId)) continue;
          seenSessionIds.add(sessionId);

          final detail = await getThinkingToolSessionDetail(recordId, sessionId);
          final createdAt = session['createdAt']?.toString() ?? detail?['createdAt']?.toString();

          items.add({
            'recordId': recordId,
            'sessionId': sessionId,
            'toolCode': session['toolCode']?.toString() ?? detail?['toolCode']?.toString(),
            'tagName': session['tagName']?.toString() ?? detail?['tagName']?.toString() ?? '',
            'beforeEmotionScore': session['beforeEmotionScore'] ?? detail?['beforeEmotionScore'],
            'afterEmotionScore': session['afterEmotionScore'] ?? detail?['afterEmotionScore'],
            'createdAt': createdAt,
            'date': _formatThinkingToolDate(createdAt),
            'preview': detail != null ? _thinkingToolPreviewFromDetail(detail) : '',
            'sortKey': createdAt ?? '',
          });
        }
      }
    }

    items.sort((a, b) => (b['sortKey'] ?? '').toString().compareTo((a['sortKey'] ?? '').toString()));
    return items;
  }

  Future<List<Map<String, dynamic>>> loadCalmMindMemories() async {
    final memories = <Map<String, dynamic>>[];
    final seenSessionIds = <int>{};
    final now = DateTime.now();
    final monthKeys = <(int, int)>{
      (now.year, now.month),
      if (now.month > 1) (now.year, now.month - 1) else (now.year - 1, 12),
    };

    for (final (year, month) in monthKeys) {
      final records = await getMonthlyRecords(year, month);
      for (final record in records) {
        final recordId = _parseRecordId(record['recordId'] ?? record['id']);
        if (recordId == null) continue;

        final sessions = await getThinkingToolSessions(recordId);
        for (final session in sessions) {
          if (session['toolCode']?.toString() != ThinkToolCodes.calmMind) continue;

          final sessionId = _parseRecordId(session['thinkingToolSessionId']);
          if (sessionId == null || seenSessionIds.contains(sessionId)) continue;
          seenSessionIds.add(sessionId);

          final detail = await getThinkingToolSessionDetail(recordId, sessionId);
          if (detail == null) continue;
          memories.add(_calmMindDetailToMemory(detail));
        }
      }
    }

    memories.sort((a, b) => (b['sortKey'] ?? '').toString().compareTo((a['sortKey'] ?? '').toString()));
    return memories;
  }

  String _encodeThinkingToolCreateBody({
    required String toolCode,
    required int tagId,
    required int beforeEmotionScore,
    required int afterEmotionScore,
    required List<Map<String, dynamic>> answers,
  }) {
    final answersJson = answers.map((answer) {
      final questionId = answer['questionId'];
      final answerText = answer['answerText'];
      final answerValue = answer['answerValue'];
      final textPart = answerText == null
          ? '"answerText":null'
          : '"answerText":${jsonEncode(answerText)}';
      final valuePart = answerValue == null
          ? '"answerValue":null'
          : '"answerValue":$answerValue';
      return '{"questionId":$questionId,$textPart,$valuePart}';
    }).join(',');

    return '{"toolCode":${jsonEncode(toolCode)},'
        '"tagId":$tagId,'
        '"beforeEmotionScore":$beforeEmotionScore,'
        '"afterEmotionScore":$afterEmotionScore,'
        '"answers":[$answersJson]}';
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
        body: _encodeThinkingToolCreateBody(
          toolCode: toolCode,
          tagId: tagId,
          beforeEmotionScore: beforeEmotionScore,
          afterEmotionScore: afterEmotionScore,
          answers: answers,
        ),
      ));
      _debugApi('createThinkingToolSession', response);
      final body = _parseJsonBody(response);
      return _isApiSuccess(response, body);
    } catch (e) {
      return false;
    }
  }

  Future<bool> saveThinkingToolSessionWithAnswers({
    required int tagId,
    required String toolCode,
    required Map<int, dynamic> answersByQuestionId,
    int beforeEmotionScore = 5,
    int afterEmotionScore = 5,
  }) async {
    final recordId = await ensureTodayRecord(beforeEmotionScore);
    if (recordId == null) return false;

    final questions = await getThinkingToolQuestions(toolCode);
    if (questions.isEmpty) return false;

    final answers = _buildThinkingToolSessionAnswers(
      questions: questions,
      answersByQuestionId: answersByQuestionId,
    );
    if (answers.isEmpty) return false;

    return createThinkingToolSession(
      recordId,
      toolCode: toolCode,
      tagId: tagId,
      beforeEmotionScore: beforeEmotionScore,
      afterEmotionScore: afterEmotionScore,
      answers: answers,
    );
  }

  Future<bool> saveThinkingToolTextAnswers({
    required String toolCode,
    required List<String> textAnswers,
    int? tagId,
    int beforeEmotionScore = 5,
    int afterEmotionScore = 5,
  }) async {
    final tags = await getThinkingToolTags();
    if (tags.isEmpty) return false;

    final resolvedTagId = tagId ?? _parseRecordId(tags.first['tagId']);
    if (resolvedTagId == null) return false;

    final questions = await getThinkingToolQuestions(toolCode);
    if (questions.isEmpty) return false;

    final answers = _buildThinkingToolAnswersFromTextList(
      questions: questions,
      textAnswers: textAnswers,
    );
    if (answers.isEmpty) return false;

    final recordId = await ensureTodayRecord(beforeEmotionScore);
    if (recordId == null) return false;

    return createThinkingToolSession(
      recordId,
      toolCode: toolCode,
      tagId: resolvedTagId,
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
