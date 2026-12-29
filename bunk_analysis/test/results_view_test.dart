import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bunk_analysis/core/constants/app_colors.dart';
import 'package:bunk_analysis/data/models/result_model.dart';
import 'package:bunk_analysis/presentation/screens/widgets/results_view.dart';

void main() {
  final semesters = [
    for (final name in ['Fourth', 'Third', 'Second', 'First'])
      SemesterSummary(
        examNo: name,
        examName: 'B.Tech (Information Science & Engineering) — $name Semester',
        examDate: name == 'Fourth' ? 'MAY 2026' : 'DECEMBER 2025',
        resultDate: '02/06/2026',
        overallClass: 'Pass',
      ),
  ];
  const rows = [
    SubjectResult(
      subjectName: 'Design and Analysis of Algorithms',
      subjectCode: 'CS3004-1',
      isPractical: false,
      cieMarks: 42,
      seeMarks: 39,
      reportedTotal: 81,
    ),
    SubjectResult(
      subjectName: 'Data Structures Lab',
      subjectCode: 'CS3002-1',
      isPractical: true,
      cieMarks: 46,
      seeMarks: 44,
    ),
  ];
  for (final dark in [true, false]) {
    testWidgets(
      'Results layout and expansion in ${dark ? "dark" : "light"} mode',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(dark ? 390 : 320, 844);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        String? selected;

        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? AppTheme.dark : AppTheme.light,
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(dark ? 1 : 1.6)),
                child: Scaffold(
                  backgroundColor: AppColorSchemeExt.of(context).pageBg,
                  appBar: AppBar(
                    title: const Text('Results'),
                    leading: const BackButton(),
                  ),
                  body: StatefulBuilder(
                    builder: (_, setState) => ResultsView(
                      semesters: semesters,
                      expandedExamNo: selected,
                      details: const {'Fourth': rows},
                      onSelect: (s) => setState(
                        () => selected = selected == null ? s.examNo : null,
                      ),
                      onReload: () {},
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('4/4'), findsOneWidget);
        expect(find.text('81'), findsNothing);
        await tester.ensureVisible(find.text('Fourth Semester'));
        await tester.tap(find.text('Fourth Semester'));
        await tester.pumpAndSettle();
        expect(selected, 'Fourth');
        expect(find.text('81'), findsOneWidget);

        expect(tester.takeException(), isNull);
        expect(find.text('Practical  44'), findsOneWidget);
        await tester.tap(find.text('Fourth Semester'));
        await tester.pumpAndSettle();
        expect(find.text('81'), findsNothing);
      },
    );
  }
}
