import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';

const androidDownloadUrl =
    'https://github.com/devdat2021/NSync/releases/tag/v2.0.0';

class AndroidInstallGate extends StatelessWidget {
  const AndroidInstallGate({super.key});

  Future<void> _openDownload(BuildContext context) async {
    try {
      if (await launchUrl(
        Uri.parse(androidDownloadUrl),
        webOnlyWindowName: '_self',
      )) {
        return;
      }
    } catch (_) {
      // Keep the release address available if the browser blocks navigation.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: SelectableText(
          'Could not open GitHub. Copy this link to your browser.\n$androidDownloadUrl',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);
    return Scaffold(
      backgroundColor: c.pageBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 52,
                          height: 52,
                          excludeFromSemantics: true,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'NSync',
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),
                  Text(
                    'Get NSync for Android',
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 28,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'On Android, use the NSync app to check your attendance, view results and access course materials.',
                    style: TextStyle(
                      color: c.textMuted,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: c.surfaceBg,
                      border: Border.all(color: c.surfaceBorder),
                      borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'NSync v2.0.0',
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text.rich(
                          TextSpan(
                            children: [
                              const TextSpan(
                                text: 'On GitHub, tap the APK under ',
                              ),
                              TextSpan(
                                text: 'Assets',
                                style: TextStyle(
                                  color: c.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const TextSpan(
                                text:
                                    ', then open the downloaded file to install NSync.',
                              ),
                            ],
                          ),
                          style: TextStyle(
                            color: c.textMuted,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: () => _openDownload(context),
                          icon: const Icon(Icons.open_in_new_rounded, size: 18),
                          label: const Text(
                            'Open GitHub release',
                            textAlign: TextAlign.center,
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: c.accentGreen,
                            foregroundColor: c.pageBg,
                            minimumSize: const Size(0, 50),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            textStyle: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
