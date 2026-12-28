import 'package:flutter/material.dart';
import '../../../data/providers/portal_scrapper.dart';

// A cancelled dialog is different from a rejected login.
Future<bool?> verifyPortalLogin(
  BuildContext context,
  PortalApi api,
  String number,
  String password,
) async {
  final challenge = await api.captcha();
  if (!context.mounted) return null;
  final answer = await showDialog<String>(
    context: context,
    builder: (_) => _VerificationDialog(challenge),
  );
  if (answer == null || !context.mounted) return null;
  return api.login(regno: number, password: password, captcha: answer);
}

class _VerificationDialog extends StatefulWidget {
  const _VerificationDialog(this.challenge);
  final Challenge challenge;

  @override
  State<_VerificationDialog> createState() => _VerificationDialogState();
}

class _VerificationDialogState extends State<_VerificationDialog> {
  String answer = '';

  void submit() {
    if (answer.isNotEmpty) Navigator.pop(context, answer);
  }

  @override
  Widget build(BuildContext context) {
    final challenge = widget.challenge;
    return AlertDialog(
      scrollable: true,
      title: const Text('Portal verification'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (challenge.text != null)
            Text(
              challenge.text!,
              style: Theme.of(context).textTheme.headlineMedium,
            )
          else
            Image.memory(challenge.bytes!, height: 64),
          const SizedBox(height: 16),
          TextField(
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            decoration: const InputDecoration(
              labelText: 'Enter the code above',
            ),
            onChanged: (value) => setState(() => answer = value.trim()),
            onSubmitted: (_) => submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: answer.isEmpty ? null : submit,
          child: const Text('Verify'),
        ),
      ],
    );
  }
}
