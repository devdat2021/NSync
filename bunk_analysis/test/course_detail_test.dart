import 'package:bunk_analysis/core/constants/app_colors.dart';
import 'package:bunk_analysis/data/models/course_attendance.dart';
import 'package:bunk_analysis/presentation/screens/course_detail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget simulator({
  bool light = false,
  int attended = 46,
  int total = 53,
  double scale = 1,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: light ? AppTheme.light : AppTheme.dark,
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(scale)),
      child: CourseDetailScreen(
        course: CourseData(
          id: 'sample',
          name: 'Linear Algebra and Its Applications',
          code: 'MA2005-1',
          color: AppColors.courseColors.first,
          attended: attended,
          total: total,
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets(
    'projected percentages respond to both counters and reset to the original attendance',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 900);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(simulator());
      await tester.pumpAndSettle();
      expect(find.text('86.8%'), findsNWidgets(2));
      expect(find.text('Safe'), findsOneWidget);
      Future<void> tap(Finder button) async {
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      await tap(find.text('+2'));
      expect(find.text('83.6%'), findsOneWidget);
      expect(find.text('Moderate · Penalty zone'), findsOneWidget);
      expect(find.text('46 attended · 9 missed · 55 total'), findsOneWidget);
      await tap(find.text('+5').first);
      expect(find.text('85.0%'), findsOneWidget);
      expect(find.text('Safe'), findsOneWidget);
      await tap(find.byTooltip('Attend one fewer'));
      await tap(find.byTooltip('Skip one fewer'));
      expect(find.text('50 attended · 8 missed · 58 total'), findsOneWidget);
      await tap(find.byTooltip('Attend one more'));
      await tap(find.byTooltip('Skip one more'));
      expect(find.text('85.0%'), findsOneWidget);
      await tap(find.text('+10').last);
      expect(find.text('At risk · Below 75%'), findsOneWidget);
      await tap(find.text('Reset'));
      expect(find.text('86.8%'), findsNWidgets(2));
      expect(
        tester
            .widget<IconButton>(
              find.byWidgetPredicate(
                (w) => w is IconButton && w.tooltip == 'Skip one fewer',
              ),
            )
            .onPressed,
        isNull,
      );
    },
  );
  testWidgets('narrow light layout supports large text and zero classes', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 740);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      simulator(light: true, attended: 0, total: 0, scale: 1.5),
    );
    await tester.pumpAndSettle();
    expect(find.text('0.0%'), findsNWidgets(2));
    await tester.drag(find.byType(ListView), const Offset(0, -560));
    await tester.pumpAndSettle();
    expect(find.text('+20'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
