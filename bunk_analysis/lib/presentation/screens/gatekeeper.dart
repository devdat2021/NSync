import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';
import 'onboarding.dart';

class SplashGatekeeper extends StatefulWidget {
  const SplashGatekeeper({super.key});

  @override
  State<SplashGatekeeper> createState() => _SplashGatekeeperState();
}

class _SplashGatekeeperState extends State<SplashGatekeeper> {
  @override
  void initState() {
    super.initState();

    checkLogin();
  }

  void goToOnboarding() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
    );
  }

  Future<void> checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final onboardingDone = prefs.getBool('onboarding_done') ?? false;
    if (!mounted) return;
    if (!onboardingDone) {
      goToOnboarding();
      return;
    }

    goToLogin();
  }

  void goToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
