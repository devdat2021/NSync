import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bunk_analysis/core/constants/app_colors.dart';
import 'package:bunk_analysis/presentation/screens/onboarding.dart';
import 'package:bunk_analysis/presentation/screens/startup_router.dart';

void main() {
  testWidgets('Fresh desktop startup shows onboarding', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const StartupRouter()),
    );
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });
}
