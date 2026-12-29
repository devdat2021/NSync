import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bunk_analysis/core/constants/app_colors.dart';
import 'package:bunk_analysis/data/models/resources.dart';
import 'package:bunk_analysis/presentation/screens/materials.dart';
import 'package:bunk_analysis/presentation/screens/settings.dart';

const files = [
  ResourceData(
    id: 'a',
    title: 'Linear Algebra • Revision notes',
    courseCode: 'MA101',
    filePath: 'a.pdf',
  ),
  ResourceData(
    id: 'b',
    title: 'Operating Systems • May 2025',
    courseCode: 'CS201',
    filePath: 'b.pdf',
  ),
];

Widget library(Future<List<ResourceData>> Function(List<String>) load) =>
    MaterialApp(
      theme: AppTheme.dark,
      home: ResourcesView(courseNames: const ['Math'], loadResources: load),
    );

void main() {
  testWidgets('offline library recovers on retry and filters locally', (
    tester,
  ) async {
    int attempts = 0;
    await tester.pumpWidget(
      library((names) async {
        attempts++;
        if (attempts == 1) throw Exception('offline');
        return files;
      }),
    );
    await tester.pumpAndSettle();
    expect(find.text('No resources found'), findsOneWidget);
    expect(find.textContaining('unavailable'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text(files.first.title), findsOneWidget);
    await tester.tap(find.text('CS201'));
    await tester.pumpAndSettle();
    expect(find.text(files.first.title), findsNothing);
    await tester.enterText(find.byType(TextField), 'algebra');
    await tester.pumpAndSettle();
    expect(find.text('No matching resources'), findsOneWidget);
    await tester.ensureVisible(find.text('Clear filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text(files.first.title), findsOneWidget);
    expect(attempts, 2);
  });
  testWidgets('empty course library', (tester) async {
    await tester.pumpWidget(library((_) async => []));
    await tester.pumpAndSettle();
    expect(find.text('No resources found'), findsOneWidget);
    expect(find.textContaining('unavailable'), findsNothing);
  });
  testWidgets('stalled request stops loading', (tester) async {
    await tester.pumpWidget(
      library((_) => Completer<List<ResourceData>>().future),
    );
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(find.text('No resources found'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
  testWidgets(
    'appearance previews, version and security dialog on narrow screens',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 700);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const SettingsScreen()),
      );
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('2.0.0'), findsOneWidget);
      await tester.tap(find.text('Security'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Logging out'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    },
  );
}
