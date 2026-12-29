import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bunk_analysis/navbar.dart';
import 'package:bunk_analysis/core/constants/app_colors.dart';
import 'package:bunk_analysis/data/models/course_attendance.dart';
import 'package:bunk_analysis/presentation/screens/profile.dart';
import 'package:bunk_analysis/presentation/screens/widgets/home_view.dart';
import 'package:bunk_analysis/presentation/screens/widgets/attendance_card.dart';

final courses = [
  for (final row in [
    ('Linear Algebra and Its Applications', 'MA2005-1', 46, 53, 0),
    ('Operating Systems', 'CS3004-1', 22, 30, 3),
    ('Computer Networks', 'CS3006-1', 32, 40, 4),
    ('Data Structures', 'CS2005-1 · Practical', 38, 40, 1),
  ])
    CourseData(
      id: row.$2,
      name: row.$1,
      code: row.$2,
      attended: row.$3,
      total: row.$4,
      color: AppColors.courseColors[row.$5],
    ),
];

Widget demo({
  bool dark = true,
  double scale = 1,
  VoidCallback? refresh,
  VoidCallback? logout,
}) {
  return MaterialApp(
    theme: dark ? AppTheme.dark : AppTheme.light,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: AppTabs(
          pageBuilder: (tab, select) => switch (tab) {
            AppTab.home => HomeView(
              name: 'ALEX MORGAN',
              courses: courses,
              loading: false,
              updated: 'updated 12 mins ago',
              onProfile: () => select(AppTab.profile),
              onResources: () => select(AppTab.resources),
              onRefresh: () async {
                refresh?.call();
              },
            ),
            AppTab.profile => Scaffold(
              backgroundColor: AppColorSchemeExt.of(context).pageBg,
              appBar: AppBar(
                backgroundColor: AppColorSchemeExt.of(context).pageBg,
                title: Text(
                  'Profile',
                  style: AppTextStyles.appBarTitle.copyWith(
                    color: AppColorSchemeExt.of(context).textPrimary,
                  ),
                ),
              ),
              body: ProfileBody(
                profile: const {
                  'fname': 'Alex Morgan',
                  'strRegno': 'CS2026001',
                  'degree': 'B.Tech (Information Science & Engineering)',
                },
                onLogout: logout ?? () {},
              ),
            ),
            _ => Center(child: Text('Opened ${tab.label}')),
          },
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('Desktop courses share a row without overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 960));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(demo());
    await tester.pumpAndSettle();
    final cards = find.byType(CourseTile);
    expect(
      tester.getTopLeft(cards.at(0)).dy,
      tester.getTopLeft(cards.at(1)).dy,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('About separates the creators from the source link', (
    tester,
  ) async {
    await tester.pumpWidget(demo());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('About NSync'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('About NSync'));
    await tester.pumpAndSettle();
    expect(find.byType(AboutDialog), findsOneWidget);
    final labels = ['Creators', 'P Devdat', 'Pramukh A Nayak', 'Source code'];
    final positions = labels
        .map((s) => tester.getCenter(find.text(s)).dy)
        .toList();
    expect(positions, orderedEquals([...positions]..sort()));
  });
  for (final dark in [true, false]) {
    testWidgets(
      'course filters, navigation and profile in ${dark ? "dark" : "light"} mode',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(dark ? 390 : 320, 844);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        var refreshes = 0;
        await tester.pumpWidget(
          demo(dark: dark, scale: dark ? 1 : 1.5, refresh: () => refreshes++),
        );
        await tester.pumpAndSettle();
        expect(find.text('Opened Results', skipOffstage: false), findsNothing);
        expect(find.text('138 of 163 classes attended'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(
          find.byTooltip('Refresh attendance'),
          160,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Refresh attendance'));
        await tester.pumpAndSettle();
        expect(refreshes, 1);
        await tester.scrollUntilVisible(
          find.text('At risk'),
          160,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.text('At risk'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('At risk'));
        await tester.pumpAndSettle();
        expect(
          tester.widget<CourseTile>(find.byType(CourseTile)).course.name,
          'Operating Systems',
        );
        await tester.tap(find.text('Results'));
        await tester.pumpAndSettle();
        expect(find.text('Opened Results'), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(
          tester.widget<CourseTile>(find.byType(CourseTile)).course.name,
          'Operating Systems',
        );
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Academic information'));
        await tester.tap(find.text('Academic information'));
        await tester.pumpAndSettle();
        expect(find.text('Programme'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'sorting does not change source order and shortcuts switch tabs',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(420, 1000);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(demo());
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Sort courses'));
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .ancestor(
              of: find.text('Lowest attendance first'),
              matching: find.byWidgetPredicate(
                (w) => w is CheckedPopupMenuItem,
              ),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CourseTile>(find.byType(CourseTile).first)
            .course
            .attended,
        22,
      );
      expect(courses.first.attended, 46);
      await tester.tap(find.text('PYQs & notes'));
      await tester.pumpAndSettle();
      expect(find.text('Opened Resources'), findsOneWidget);
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Open profile'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Log out'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Log out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Log out of NSync?'), findsNothing);
    },
  );
}
