import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef ProxyCall = Future<Map<String, dynamic>> Function(Map<String, dynamic>);

Future<Map<String, dynamic>> _invoke(Map<String, dynamic> request) async {
  final response = await Supabase.instance.client.functions
      .invoke('portal-proxy', body: request)
      .timeout(const Duration(seconds: 30));
  return response.data as Map<String, dynamic>;
}

// Each login owns its cookie. Keep it out of browser storage and logs.
class PortalWebAdapter implements HttpClientAdapter {
  PortalWebAdapter({this.invoke = _invoke});
  final ProxyCall invoke;
  String? _cookie;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final query = options.queryParameters;
    final action = switch (options.path) {
      '/get_captcha.php' => 'captcha',
      '/signin.php' => 'login',
      '/src/profile.php' => 'profile',
      _ => switch (query['a']) {
        'viewAttendanceDetsummary' => 'attendance',
        'viewIaMarksNew' => 'ia-marks',
        'getResAll' => 'results',
        'getResults' => 'result-detail',
        _ => throw UnsupportedError('Unknown portal request'),
      },
    };
    if (action == 'captcha') _cookie = null;
    final response = await invoke({
      'action': action,
      if (_cookie != null) 'cookie': _cookie,
      if (action == 'login') ...{
        'regno': options.data['regno'],
        'password': options.data['passwd'],
        'captcha': options.data['captcha'],
      },
      if (action == 'result-detail') ...{
        'examNo': query['examno'],
        'registrationNumber': query['regno'],
        'degree': query['degree'],
      },
    });
    final status = response['status'] as int;
    final cookie = response['cookie'] as String?;
    if (cookie != null && cookie.isNotEmpty) _cookie = cookie;
    final body = response['body'] as String;
    return ResponseBody.fromBytes(
      action == 'captcha' ? base64Decode(body) : utf8.encode(body),
      status,
      headers: {
        // Let PortalApi check HTTP status and HTML redirects before decoding JSON.
        'content-type': [
          action == 'captcha'
              ? response['contentType'] as String
              : 'text/plain; charset=utf-8',
        ],
        'x-session-ready': ['${_cookie != null}'],
      },
    );
  }

  @override
  void close({bool force = false}) {
    _cookie = null;
  }
}
