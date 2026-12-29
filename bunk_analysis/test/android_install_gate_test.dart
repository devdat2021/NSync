import 'package:bunk_analysis/core/constants/app_colors.dart';
import 'package:bunk_analysis/presentation/screens/android_install_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Android gate offers one release on narrow screens', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final theme in [AppTheme.dark, AppTheme.light]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(1.5)),
            child: AndroidInstallGate(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Open GitHub release'));
      expect(find.bySubtype<FilledButton>(), findsOneWidget);
      expect(find.text('NSync v2.0.0'), findsOneWidget);
      expect(
        androidDownloadUrl,
        'https://github.com/devdat2021/NSync/releases/tag/v2.0.0',
      );
      expect(tester.takeException(), isNull);
    }
  });
}
