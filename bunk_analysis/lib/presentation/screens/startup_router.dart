import 'package:flutter/material.dart';
import '../../core/platform/android_web_detection.dart';
import 'android_install_gate.dart';
import 'gatekeeper.dart';

class StartupRouter extends StatelessWidget {
  const StartupRouter({super.key});

  @override
  Widget build(BuildContext context) {
    if (isAndroidWeb) {
      return const AndroidInstallGate();
    }
    return const SplashGatekeeper();
  }
}
