import '../../core/security/credential_vault.dart';
import '../../core/security/access_control.dart';
import '../../data/providers/portal_scrapper.dart';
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
      // Remove the obsolete session from earlier builds.
      await CredentialVault.storage.delete(key: 'portal_session_v1');
      final number = await CredentialVault.getRegno();
      final password = await CredentialVault.getPassword();
      if (number != null && password != null && mounted) {
        final api = PortalApi();
        if (!mounted) return;
        final challenge = await api.captcha();
        final success = await api.login(
          regno: number,
          password: password,
          captcha: challenge.text.toString(),
        );
        if (success) {
          if (await AccessControlService.isBlocked(number)) {
            await CredentialVault.clearCredentials();
            if (mounted)
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const BlockAccessScreen()),
              );
            return;
          }
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomePage(title: 'NSync')),
          );
          return;
        }
      }
    } catch (_) {
      // Let the user retry from the sign-in screen.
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
