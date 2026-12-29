import 'package:flutter/material.dart';
import '../../../data/providers/portal_scrapper.dart';
import '../../../core/constants/app_colors.dart';

Future<bool> verifyPortalLogin(
  PortalApi api,
  String number,
  String password,
  String answer,
) => api.login(regno: number, password: password, captcha: answer.trim());

class PortalVerification extends StatefulWidget {
  const PortalVerification({
    super.key,
    required this.api,
    required this.controller,
    required this.busy,
  });
  final PortalApi api;
  final TextEditingController controller;
  final bool busy;

  @override
  State<PortalVerification> createState() => _PortalVerificationState();
}

class _PortalVerificationState extends State<PortalVerification> {
  late Future<Challenge> _request = widget.api.captcha();

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);
    return FutureBuilder<Challenge>(
      future: _request,
      builder: (context, snapshot) {
        final loading = snapshot.connectionState != ConnectionState.done;
        final challenge = loading ? null : snapshot.data;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: BoxDecoration(
                color: c.pageBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.surfaceBorder),
              ),
              padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Center(
                      child: loading
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : challenge == null
                          ? Text(
                              'Could not load code. Tap refresh.',
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 13,
                              ),
                            )
                          : challenge.text != null
                          ? FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                challenge.text!,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 6,
                                  fontSize: 23,
                                  color: c.textPrimary,
                                ),
                              ),
                            )
                          : Image.memory(
                              challenge.bytes!,
                              height: 52,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) =>
                                  const Text('Refresh code'),
                            ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh code',
                    icon: Icon(Icons.refresh_rounded, color: c.textPrimary),
                    onPressed: loading || widget.busy
                        ? null
                        : () {
                            widget.controller.clear();
                            setState(() {
                              _request = widget.api.captcha();
                            });
                          },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: widget.controller,
              enabled: challenge != null && !widget.busy,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.done,
              style: TextStyle(color: c.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                prefixIcon: Icon(
                  Icons.verified_user_outlined,
                  color: c.textMuted,
                  size: 19,
                ),
                filled: true,
                fillColor: c.pageBg,
                hintText: 'Enter the code above',
                hintStyle: TextStyle(color: c.textMuted, fontSize: 13),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: c.surfaceBorder),
                ),
              ),
              validator: (value) => challenge == null
                  ? 'Wait for a code or tap refresh'
                  : value == null || value.trim().isEmpty
                  ? 'Enter the verification code'
                  : null,
            ),
          ],
        );
      },
    );
  }
}
