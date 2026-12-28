import '../../core/security/credential_vault.dart';
import '../../core/security/access_control.dart';
import '../../data/providers/portal_scrapper.dart';
import '../../data/repositories/attendance_data.dart';
import 'dashboard_screen.dart';
import 'block_access.dart';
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

    try {
      final number = await CredentialVault.getRegno();
      if (number != null) {
        final api = PortalApi();
        final profile = await api.restoreSession(number);
        if (profile != null) {
          if (await AccessControlService.isBlocked(number)) {
            await CredentialVault.clearCredentials();
            if (mounted)
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const BlockAccessScreen()),
              );
            return;
          }
          await LocalCache.saveProfile(profile);
          if (!mounted) return;
          PortalApi.active = api;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomePage(title: 'NSync')),
          );
          return;
        }
      }
    } catch (_) {
      // A network error does not invalidate the stored session.
    }
    if (mounted) goToLogin();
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
