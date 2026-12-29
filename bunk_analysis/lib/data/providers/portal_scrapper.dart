import 'package:flutter/foundation.dart' show kIsWeb;
import 'portal_web.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:cookie_jar/cookie_jar.dart';
import '../models/result_model.dart';
import '../models/ia_marks.dart';
import '../repositories/result_data.dart';

typedef Challenge = ({String? text, Uint8List? bytes});

class PortalApi {
  late final Dio dio;
  late final _cookies = CookieJar();
  static PortalApi? signedIn;
  bool _challengeReady = false;

  final bool _web;
  PortalApi({ProxyCall? proxy}) : _web = kIsWeb || proxy != null {
    dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 30),
        baseUrl: 'https://studentportal.universitysolutions.in',
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      ),
    );

    if (_web) {
      dio.httpClientAdapter = proxy == null
          ? PortalWebAdapter()
          : PortalWebAdapter(invoke: proxy);
    } else {
      dio.interceptors.add(CookieManager(_cookies));
    }
  }

  Future<Challenge> captcha() async {
    _challengeReady = false;
    if (!_web) await _cookies.deleteAll();
    final response = await dio.get<List<int>>(
      '/get_captcha.php',
      options: Options(
        responseType: ResponseType.bytes,
        headers: {'Cache-Control': 'no-cache'},
      ),
    );
    final hasSession = _web
        ? response.headers.value("x-session-ready") == "true"
        : (await _cookies.loadForRequest(
            Uri.parse(dio.options.baseUrl + '/signin.php'),
          )).any((c) => c.name == 'PHPSESSID' && c.value.isNotEmpty);
    if (!hasSession || response.data == null || response.data!.isEmpty) {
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

  Future<List<IaSubject>> fetchIaMarks() async {
    final response = await _get('/app.php', {
      'a': 'viewIaMarksNew',
      'univcode': '049',
    });
    return parseIaMarks(response);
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
    return parseSemesterResults(body);
  }
}

class PortalSessionExpired implements Exception {
  const PortalSessionExpired();
}
