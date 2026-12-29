import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:bunk_analysis/data/providers/portal_scrapper.dart';

void main() {
  test(
    'Web sign-in keeps the verification cookie and honors rotation',
    () async {
      final calls = <Map<String, dynamic>>[];
      final api = PortalApi(
        proxy: (request) async {
          calls.add(request);
          final action = request['action'];
          return {
            'contentType': 'application/json',
            'status': action == 'profile' ? 403 : 200,
            if (action == 'captcha') 'cookie': 'PHPSESSID=initial',
            if (action == 'login') 'cookie': 'PHPSESSID=rotated',
            'body': switch (action) {
              'captcha' => base64Encode(utf8.encode('{"captcha":"012345"}')),
              'login' => '{"error_code":0}',
              _ => '{"data":[]}',
            },
          };
        },
      );
      expect((await api.captcha()).text, '012345');
      expect(
        await api.login(regno: 'user', password: 'a&b', captcha: '012345'),
        isTrue,
      );
      expect(calls.last, {
        'action': 'login',
        'password': 'a&b',
        'regno': 'user',
        'cookie': 'PHPSESSID=initial',
        'captcha': '012345',
      });
      await api.fetchAttendance();
      await api.fetchIaMarks();
      await api.fetchAllResults();
      expect(calls.skip(2).map((r) => r['action']), [
        'attendance',
        'ia-marks',
        'results',
      ]);
      expect(
        calls.skip(2).every((r) => r['cookie'] == 'PHPSESSID=rotated'),
        isTrue,
      );
      await expectLater(api.profile(), throwsA(isA<PortalSessionExpired>()));
      await api.captcha();
      expect(calls.last.containsKey('cookie'), isFalse);
    },
  );

  test('Web verification needs a session cookie', () async {
    final api = PortalApi(
      proxy: (_) async => {
        'status': 200,
        'contentType': 'image/png',
        'body': base64Encode([1, 2]),
      },
    );
    await expectLater(api.captcha(), throwsFormatException);
  });
}
