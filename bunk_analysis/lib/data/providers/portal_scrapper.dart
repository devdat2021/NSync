import 'dart:io' show Cookie;
import '../../core/security/credential_vault.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:cookie_jar/cookie_jar.dart';
import '../models/result_model.dart';
import '../repositories/result_data.dart';

typedef Challenge = ({String? text, Uint8List? bytes});

class PortalApi {
  static PortalApi? active;
  late final Dio dio;
  final _cookies = CookieJar();
  bool _challengeReady = false;

  PortalApi() {
    dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 30),
        baseUrl: 'https://studentportal.universitysolutions.in',
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      ),
    );

    dio.interceptors.add(CookieManager(_cookies));
  }

  static const _sessionKey = 'portal_session_v1';
  static Future<void> forgetSession() =>
      CredentialVault.storage.delete(key: _sessionKey);

  // Only called after the portal accepts sign-in and returns this student's profile.
  Future<void> rememberSession(String account, String student) async {
    final cookies = await _cookies.loadForRequest(
      Uri.parse(dio.options.baseUrl + '/app.php'),
    );
    for (final cookie in cookies) {
      if (cookie.name != 'PHPSESSID' || cookie.value.isEmpty) continue;
      await CredentialVault.storage.write(
        key: _sessionKey,
        value: jsonEncode({
          'account': account,
          'student': student,
          'id': cookie.value,
          'expires': cookie.expires?.millisecondsSinceEpoch,
        }),
      );
      return;
    }
    await forgetSession();
  }

  Future<String?> fetchCaptcha() async {
    _challengeReady = false;
    await _cookies.deleteAll();

    try {
      final response = await dio.get(
        '/get_captcha.php',
        options: Options(
          responseType: ResponseType.bytes, // works for both JSON and image
          headers: {'Cache-Control': 'no-cache'},
        ),
      );

      // Ensure we received a session cookie
      final cookies = await _cookies.loadForRequest(
        Uri.parse('${dio.options.baseUrl}/signin.php'),
      );
      if (!cookies.any((c) => c.name == 'PHPSESSID' && c.value.isNotEmpty) ||
          response.data == null ||
          response.data!.isEmpty) {
        throw const FormatException('Missing CAPTCHA session');
      }

      final bytes = response.data!;
      final contentType = response.headers.value('content-type') ?? '';

      // Case 1: Server returned an image
      if (contentType.startsWith('image/')) {
        // You would normally show the image. For text-only callers we return null.
        _challengeReady = true;
        return null;
      }

      // Case 2: Server returned JSON {"captcha":"101336"}
      final decoded = jsonDecode(utf8.decode(bytes));
      final value = decoded['captcha'];

      if ((value is! String && value is! int) ||
          value.toString().trim().isEmpty) {
        throw const FormatException('Invalid CAPTCHA');
      }

      _challengeReady = true;
      return value.toString();
    } on DioException catch (e) {
      print('Dio error fetching captcha: ${e.message}');
      return null;
    } catch (e) {
      print('Captcha error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> restoreSession(String account) async {
    final raw = await CredentialVault.storage.read(key: _sessionKey);
    if (raw == null) return null;
    try {
      final record = jsonDecode(raw);
      if (record is! Map ||
          record['account'] != account ||
          record['id'] is! String ||
          (record['expires'] != null &&
              record['expires'] <= DateTime.now().millisecondsSinceEpoch)) {
        throw const PortalSessionExpired();
      }
      final cookie = Cookie('PHPSESSID', record['id'])
        ..path = '/'
        ..secure = true
        ..httpOnly = true;
      await _cookies.saveFromResponse(Uri.parse(dio.options.baseUrl + '/'), [
        cookie,
      ]);
      final current = await profile();
      if (current['strRegno'] != record['student'])
        throw const PortalSessionExpired();
      await rememberSession(account, current['strRegno']);
      return current;
    } on PortalSessionExpired {
      await forgetSession();
      await _cookies.deleteAll();
      return null;
    }
  }

  Future<Challenge> captcha() async {
    _challengeReady = false;
    await _cookies.deleteAll();
    final response = await dio.get<List<int>>(
      '/get_captcha.php',
      options: Options(
        responseType: ResponseType.bytes,
        headers: {'Cache-Control': 'no-cache'},
      ),
    );
    final cookies = await _cookies.loadForRequest(
      Uri.parse(dio.options.baseUrl + '/signin.php'),
    );
    if (!cookies.any((c) => c.name == 'PHPSESSID' && c.value.isNotEmpty) ||
        response.data == null ||
        response.data!.isEmpty) {
      throw const FormatException('Missing CAPTCHA session');
    }

    final bytes = response.data!;
    if (response.headers.value('content-type')?.startsWith('image/') == true) {
      _challengeReady = true;
      return (text: null, bytes: Uint8List.fromList(bytes));
    }
    final value = jsonDecode(utf8.decode(bytes))['captcha'];
    if ((value is! String && value is! int) || value.toString().trim().isEmpty)
      throw const FormatException('Invalid CAPTCHA');
    _challengeReady = true;
    return (text: value.toString(), bytes: null);
  }

  Future<bool> login({
    required String regno,
    required String password,
    required String captcha,
  }) async {
    if (!_challengeReady || captcha.trim().isEmpty) return false;
    _challengeReady = false;
    final response = await dio.post(
      '/signin.php',
      options: Options(contentType: Headers.formUrlEncodedContentType),
      data: {'regno': regno, 'passwd': password, 'captcha': captcha.trim()},
    );
    dynamic body = response.data;
    if (body is String) body = jsonDecode(body);
    if (body is List && body.isNotEmpty) body = body.first;
    if (body is! Map) return false;
    final code = body['error_code'] ?? body['error'] ?? body['status'];
    return {'0', 'success', '200'}.contains(code.toString().toLowerCase());
  }

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, dynamic>? params,
  ]) async {
    final response = await dio.get(
      path,
      queryParameters: params,
      options: Options(
        followRedirects: false,
        validateStatus: (s) => s != null && (s < 400 || s == 401 || s == 403),
      ),
    );
    final body = response.data;
    if (response.statusCode != 200 ||
        (body is String && body.trimLeft().startsWith('<'))) {
      throw const PortalSessionExpired();
    }
    final decoded = body is String ? jsonDecode(body) : body;
    if (decoded is! Map<String, dynamic>)
      throw const FormatException('Unexpected portal response');
    if (['401', '403'].contains(decoded['error_code']?.toString()))
      throw const PortalSessionExpired();
    return decoded;
  }

  Future<Map<String, dynamic>> profile() async {
    final data = await _get('/src/profile.php');
    if ((data['strRegno']?.toString().trim() ?? '').isEmpty)
      throw const FormatException('Missing student number');
    return data;
  }

  Future<Map<String, dynamic>> fetchAttendance() async {
    final data = await _get('/app.php', {
      'a': 'viewAttendanceDetsummary',
      'univcode': '049',
    });
    if (data['data'] is! List)
      throw const FormatException('Invalid attendance');
    return data;
  }

  Future<List<SemesterSummary>> fetchAllResults() async {
    final body = await _get('/src/results_new.php', {
      'a': 'getResAll',
      '_': DateTime.now().millisecondsSinceEpoch,
    });
    return (body['data'] as List)
        .map((e) => SemesterSummary.fromJson(e))
        .toList();
  }

  Future<List<SubjectResult>> fetchSemesterDetail(
    String examNo,
    String regno,
    String degree,
  ) async {
    if ([examNo, regno, degree].any((v) => v.trim().isEmpty))
      throw const FormatException('Missing exam details');
    final body = await _get('/src/results_new.php', {
      'a': 'getResults',
      'examno': examNo,
      'regno': regno,
      'degree': degree,
    });
    return parseSubjectResults(body['data'] as Map<String, dynamic>);
  }
}

class PortalSessionExpired implements Exception {
  const PortalSessionExpired();
}
