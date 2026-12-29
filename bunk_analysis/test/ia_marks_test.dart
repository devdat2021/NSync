import 'package:bunk_analysis/core/constants/app_colors.dart';
import 'package:bunk_analysis/data/models/ia_marks.dart';
import 'package:bunk_analysis/data/providers/portal_scrapper.dart';
import 'package:bunk_analysis/presentation/screens/widgets/resources_card.dart';
import 'package:bunk_analysis/presentation/screens/ia_marks.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'IA request uses the supplied endpoint and keeps zero and absent scores',
    () async {
      final api = PortalApi();
      api.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            expect(request.method, 'GET');
            expect(request.uri.path, '/app.php');
            expect(request.uri.queryParameters, {
              'a': 'viewIaMarksNew',
              'univcode': '049',
            });
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 200,
                data: {
                  'data': [
                    {
                      'fsubname': 'Networks',
                      'fsubcode': 'CS101',
                      'IA_1': 0,
                      'IA_2': 'AB',
                      'IA_3': null,
                    },
                  ],
                },
              ),
            );
          },
        ),
      );
      final subject = (await api.fetchIaMarks()).single;
      expect(subject.code, 'CS101');
      expect(subject.marks.map((m) => m.score), ['0', 'AB', '—']);
    },
  );

  test('empty and unknown payloads have different states', () {
    expect(parseIaMarks({'body': []}), isEmpty);
    expect(
      () => parseIaMarks({
        'data': [
          {'subject': 'Networks', 'unknown': 20},
        ],
      }),
      throwsFormatException,
    );
  });

  testWidgets('subject expands and shows the published scores', (tester) async {
    final subject = parseIaMarks({
      'body': [
        {
          'subject': 'Networks',
          'testname': 'Quiz',
          'marks': 8.5,
          'maxmarks': 10,
        },
        {
          'subject': 'Networks',
          'testname': 'Assignment',
          'marks': 12,
          'maxmarks': 15,
        },
      ],
    }).single;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: IaSubjectCard(subject: subject)),
      ),
    );
    expect(find.text('Quiz'), findsNothing);
    await tester.tap(find.text('Networks'));
    await tester.pumpAndSettle();
    expect(find.text('8.5 / 10'), findsOneWidget);
    expect(find.text('12 / 15'), findsOneWidget);
  });

  testWidgets(
    'Home shortcut opens IA marks and reloads without stored credentials',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: HomeShortcuts(onResources: () {})),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('IA Marks'));
      await tester.tap(find.text('IA Marks'));
      await tester.pumpAndSettle();
      expect(find.byType(IaMarksScreen), findsOneWidget);
      expect(find.textContaining('Portal verification'), findsOneWidget);
      await tester.tap(find.text('Reload IA marks'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Reload IA marks'), findsOneWidget);
    },
  );
}
