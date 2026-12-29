import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/security/credential_vault.dart';
import '../../data/models/ia_marks.dart';
import '../../data/providers/portal_scrapper.dart';
import '../../data/providers/portal_debug.dart';

class IaMarksScreen extends StatefulWidget {
  const IaMarksScreen({super.key});

  @override
  State<IaMarksScreen> createState() => _IaMarksScreenState();
}

class _IaMarksScreenState extends State<IaMarksScreen> {
  Future<List<IaSubject>>? _marks;

  Future<List<IaSubject>> _load(BuildContext context) async {
    final api = PortalApi();
    watchPortal(api.dio);
    final regno = await CredentialVault.getRegno();
    final password = await CredentialVault.getPassword();
    if (!context.mounted) return const [];
    if (regno == null || password == null) throw const PortalSessionExpired();
    final challenge = await api.captcha();
    final success = await api.login(
      regno: regno,
      password: password,
      captcha: challenge.text.toString(),
    );
    if (!success) throw const PortalSessionExpired();
    return api.fetchIaMarks();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);
    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        backgroundColor: c.pageBg,
        foregroundColor: c.textPrimary,
        elevation: 0,
        title: Text(
          'IA Marks',
          style: AppTextStyles.appBarTitle.copyWith(color: c.textPrimary),
        ),
      ),
      body: FutureBuilder<List<IaSubject>>(
        future: _marks ??= _load(context),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return Center(
              child: CircularProgressIndicator(color: c.accentGreen),
            );
          }
          final subjects = snapshot.data;
          if (subjects == null || subjects.isEmpty) {
            final message = switch (snapshot.error) {
              null => 'No IA marks have been published yet.',
              PortalSessionExpired() =>
                'Portal verification is required to load IA marks.',
              FormatException() =>
                'The portal returned an unfamiliar IA marks format.',
              _ => 'Could not load IA marks. Check your connection.',
            };
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.fact_check_outlined,
                      color: c.textMuted,
                      size: 32,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textPrimary),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _marks = null;
                        });
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reload IA marks'),
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: subjects.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, index) => IaSubjectCard(subject: subjects[index]),
          );
        },
      ),
    );
  }
}

class IaSubjectCard extends StatelessWidget {
  const IaSubjectCard({super.key, required this.subject});
  final IaSubject subject;

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      side: BorderSide(color: c.surfaceBorder),
    );
    return Material(
      color: c.surfaceBg,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: shape,
        collapsedShape: shape,
        iconColor: c.accentGreen,
        collapsedIconColor: c.textMuted,
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: c.accentGreen.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          ),
          child: Icon(
            Icons.assignment_outlined,
            color: c.accentGreen,
            size: 19,
          ),
        ),
        title: Text(
          subject.name,
          style: AppTextStyles.courseName.copyWith(
            color: c.textPrimary,
            fontSize: 13,
          ),
        ),
        subtitle: subject.code.isEmpty
            ? null
            : Text(
                subject.code,
                style: AppTextStyles.statLabel.copyWith(color: c.textMuted),
              ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          Divider(color: c.divider),
          for (final mark in subject.marks)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      mark.label,
                      style: TextStyle(color: c.textPrimary, fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      mark.score,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        color: c.accentGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
