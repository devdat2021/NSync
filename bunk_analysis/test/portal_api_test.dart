import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bunk_analysis/data/providers/portal_scrapper.dart';

class FakePortal implements HttpClientAdapter {
  final calls = <RequestOptions>[];
  bool image = false;
  String form = '';
  bool expired = false;
  @override
  void close({bool force = false}) {}
  @override
  Future<ResponseBody> fetch(
    RequestOptions request,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    calls.add(request);
    if (request.uri.path == '/get_captcha.php') {
      return ResponseBody.fromBytes(
        image ? [1, 2] : utf8.encode('{"captcha":"012345"}'),
        200,
        headers: {
          'content-type': [image ? 'image/png' : 'application/json'],
          'set-cookie': ['PHPSESSID=sample; Path=/; Secure; HttpOnly'],
        },
      );
    }
    expect(request.headers['cookie'], 'PHPSESSID=sample');
    if (expired) return ResponseBody.fromString('<html>login</html>', 200);
    if (stream != null)
      form = utf8.decode(await stream.expand((v) => v).toList());
    final data = switch (request.uri.queryParameters['a'] ?? request.uri.path) {
      '/signin.php' => [
        {'error_code': 0},
      ],
      '/src/profile.php' => {'strRegno': 'Student'},
      'viewAttendanceDetsummary' => {'data': []},
      'getResAll' => {
        'data': [
          {'year': 'Exam'},
        ],
      },
      'getResults' => {
        'data': {
          'Math [M]': {
            '1': {'m': '12', 's': 'SEE'},
          },
        },
      },
      _ => throw StateError('unexpected endpoint'),
    };
    return ResponseBody.fromString(jsonEncode(data), 200);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));
  test('restores a validated session and clears it after expiry', () async {
    final fake = FakePortal();
    final first = PortalApi();
    first.dio.httpClientAdapter = fake;
    await first.captcha();
    await first.login(regno: 'phone', password: 'test', captcha: '012345');
    final profile = await first.profile();
    await first.rememberSession('phone', profile['strRegno']);
    fake.calls.clear();
    final next = PortalApi();
    next.dio.httpClientAdapter = fake;
    expect(await next.restoreSession('phone'), profile);
    expect(fake.calls.single.uri.path, '/src/profile.php');
    fake.expired = true;
    expect(await next.restoreSession('phone'), isNull);
    fake.calls.clear();
    expect(await next.restoreSession('phone'), isNull);
    expect(fake.calls, isEmpty);
  });
  test('CAPTCHA cookie is reused for login and student requests', () async {
    final api = PortalApi();
    final fake = FakePortal();
    api.dio.httpClientAdapter = fake;
    Future<bool> login() =>
        api.login(regno: 'phone', password: 'a&b', captcha: '012345');
    expect(await login(), false);
    fake.image = true;
    expect((await api.captcha()).bytes, [1, 2]);
    fake.image = false;
    expect((await api.captcha()).text, '012345');
    expect(await login(), true);
    expect(await login(), false);
    expect(fake.calls.last.method, 'POST');
    expect(Uri.splitQueryString(fake.form), {
      'regno': 'phone',
      'passwd': 'a&b',
      'captcha': '012345',
    });
    expect((await api.profile())['strRegno'], 'Student');
    expect(fake.calls.last.method, 'GET');
    await api.fetchAttendance();
    expect(fake.calls.last.uri.queryParameters, {
      'a': 'viewAttendanceDetsummary',
      'univcode': '049',
    });
    final sem = (await api.fetchAllResults()).single;
    expect(
      fake.calls.last.uri.queryParameters.keys,
      unorderedEquals(['a', '_']),
    );
    final marks = await api.fetchSemesterDetail(
      sem.examNo,
      'Student',
      'BT - Science & Engineering',
    );
    expect(marks.single.seeMarks, 12);
    expect(fake.calls.last.uri.queryParameters, {
      'a': 'getResults',
      'examno': 'Exam',
      'regno': 'Student',
      'degree': 'BT - Science & Engineering',
    });
    fake.expired = true;
    await expectLater(
      api.fetchAttendance(),
      throwsA(isA<PortalSessionExpired>()),
    );
  });
}
