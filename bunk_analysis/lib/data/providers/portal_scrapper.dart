import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/result_model.dart';
import '../repositories/result_data.dart';
import '../../core/security/credential_vault.dart';

class PortalApi {
  late Dio dio;
  String? _webPortalCookie;

  PortalApi() {
    dio = Dio(
      BaseOptions(
        baseUrl: 'https://studentportal.universitysolutions.in',
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      ),
    );

    if (!kIsWeb) {
      dio.interceptors.add(CookieManager(CookieJar()));
    }
  }

  Future<bool> login({required String regno, required String password}) async {
    try {
      final dynamic resp;
      if (kIsWeb) {
        resp = await _webRequest({
          'action': 'login',
          'regno': regno,
          'password': password,
        });
      } else {
        final response = await dio.post(
          '/signin.php',
          data: {'regno': regno, 'passwd': password},
        );
        resp = response.data;
      }

      Map<String, dynamic>? map;

      if (resp is Map) {
        map = Map<String, dynamic>.from(resp);
      } else if (resp is String) {
        try {
          final parsed = json.decode(resp);
          if (parsed is Map) map = Map<String, dynamic>.from(parsed);
          if (parsed is List && parsed.isNotEmpty && parsed[0] is Map) {
            map = Map<String, dynamic>.from(parsed[0]);
          }
        } catch (e) {
          // Not JSON: log and return false
          print(
            'PortalApi.login: non-JSON response: ${resp.substring(0, resp.length > 200 ? 200 : resp.length)}',
          );
          return false;
        }
      } else if (resp is List && resp.isNotEmpty && resp[0] is Map) {
        map = Map<String, dynamic>.from(resp[0]);
      }

      if (map == null) {
        print('PortalApi.login: unexpected response type: ${resp.runtimeType}');
        return false;
      }

      // Accept numeric or string error_code, and tolerate alternative keys
      final dynamic errorCode =
          map['error_code'] ?? map['error'] ?? map['status'];
      if (errorCode == null) {
        print('PortalApi.login: no error_code in response: $map');
        return false;
      }

      final codeStr = errorCode.toString();
      return codeStr == '0' ||
          codeStr.toLowerCase() == 'success' ||
          codeStr == '200';
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<Response> profile() async {
    if (kIsWeb) {
      return Response(
        data: await _webRequest({
          'action': 'profile',
          'cookie': _webPortalCookie,
        }),
        requestOptions: RequestOptions(path: '/src/profile.php'),
      );
    }
    return await dio.post('/src/profile.php');
  }

  Future<Response> fetchAttendance() async {
    String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    if (kIsWeb) {
      return Response(
        data: await _webRequest({
          'action': 'attendance',
          'cookie': _webPortalCookie,
          'date': today,
        }),
        requestOptions: RequestOptions(path: '/app.php'),
      );
    }
    return await dio.get(
      '/app.php',
      queryParameters: {
        'a': 'viewAttendanceDetsummary',
        'univcode': '049',
        'date': today,
      },
    );
  }

  Future<dynamic> _webRequest(Map<String, dynamic> body) async {
    final response = await Supabase.instance.client.functions.invoke(
      'portal-proxy',
      body: body,
    );
    final envelope = Map<String, dynamic>.from(response.data as Map);
    final cookie = envelope['cookie'];
    if (cookie is String && cookie.isNotEmpty) {
      _webPortalCookie = cookie;
    }

    final rawBody = envelope['body'];
    if (rawBody is String) {
      try {
        return jsonDecode(rawBody);
      } catch (_) {
        return rawBody;
      }
    }
    return rawBody;
  }

  // Future<List<SemesterSummary>> fetchAllResults(String usn) async {
  //   final response = await dio.get(
  //     '/src/results_new.php',
  //     queryParameters: {'a': 'getResAll', 'UNIVCODE': '049', 'REGNO': usn},
  //   );

  //   print('REQUEST URL: ${response.requestOptions.uri}'); // ← add this
  //   print('RAW RESPONSE: ${response.data}');

  //   final raw = response.data;
  //   final json = raw is String ? jsonDecode(raw) : raw;

  //   final data = json['data'] as List<dynamic>;
  //   return data.map((e) => SemesterSummary.fromJson(e)).toList();
  // }
  Future<List<SemesterSummary>> fetchAllResults() async {
    if (kIsWeb) {
      final response = await _webRequest({
        'action': 'results',
        'cookie': _webPortalCookie,
        'registrationNumber': await CredentialVault.getRegno(),
      });
      final data = response['data'] as List<dynamic>;
      return data.map((e) => SemesterSummary.fromJson(e)).toList();
    }
    // final response = await dio.get('/src/results_new.php?a=getResAll');

    // print(response.data);
    // print(response.data.runtimeType);
    final response = await dio.get(
      'https://studentportal.universitysolutions.in/src/results_new.php',
      queryParameters: {
        'a': 'getResAll',
        'UNIVCODE': '049',
        'REGNO': 'NNM24IS145',
      },
    );

    print(response.requestOptions.uri);
    print(response.data);
    final json = response.data is String
        ? jsonDecode(response.data)
        : response.data;

    print(json.runtimeType);
    print(json['data'].runtimeType);

    final data = json['data'] as List<dynamic>;
    return data.map((e) => SemesterSummary.fromJson(e)).toList();
  }
  // Future<List<SemesterSummary>> fetchAllResults() async {
  //   final response = await dio.get('/src/results_new.php?a=getResAll');
  //   final data = response.data['data'] as List<dynamic>;
  //   return data.map((e) => SemesterSummary.fromJson(e)).toList();
  // }

  Future<List<SubjectResult>> fetchSemesterDetail(
    String examNo,
    String regno,
  ) async {
    if (kIsWeb) {
      final response = await _webRequest({
        'action': 'result-detail',
        'cookie': _webPortalCookie,
        'examNo': examNo,
        'registrationNumber': regno,
      });
      final data = response['data'] as Map<String, dynamic>;
      return parseSubjectResults(data);
    }
    final response = await dio.get(
      '/src/results_new.php?a=getResDet&examno=$examNo&regno=$regno',
    );
    final json = response.data is String
        ? jsonDecode(response.data)
        : response.data;

    final data = json['data'] as Map<String, dynamic>;
    return parseSubjectResults(data);
  }
}
