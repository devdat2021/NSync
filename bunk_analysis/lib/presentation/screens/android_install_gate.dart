import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';

const androidDownloadUrl =
    'https://github.com/devdat2021/NSync/releases/tag/v1.1.1';

class AndroidInstallGate extends StatelessWidget {
  const AndroidInstallGate({super.key});

  Future<void> _openDownload() async {
    await launchUrl(
      Uri.parse(androidDownloadUrl),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColorSchemeExt.of(context);

    return Scaffold(
      backgroundColor: colors.pageBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: colors.surfaceBg,
                  borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                  border: Border.all(color: colors.surfaceBorder),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 92,
                      height: 92,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colors.accentGreen.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                        border: Border.all(
                          color: colors.accentGreen.withOpacity(0.35),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Bro 😭',
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "It's literally a small app.",
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'You really came all the way to the website instead? 💀',
                      style: TextStyle(
                        color: colors.textMuted,
                        fontSize: 14,
                        height: 1.45,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Just install NSync dawg. It'll take like 30 seconds.",
                      style: TextStyle(
                        color: colors.textMuted,
                        fontSize: 14,
                        height: 1.45,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Absolutely not. 💀',
                      style: TextStyle(
                        color: colors.accentGreen,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Android users belong in the app.\nGo install NSync.',
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 14,
                        height: 1.45,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _openDownload,
                        icon: const Icon(Icons.phone_android_rounded),
                        label: const Text('GET THE APP'),
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.accentGreen,
                          foregroundColor: colors.pageBg,
                          minimumSize: const Size.fromHeight(50),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppDimens.radiusMd,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
