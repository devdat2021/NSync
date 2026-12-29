import '../../core/security/credential_vault.dart';
// lib/presentation/screens/results_screen.dart

import 'package:flutter/material.dart';
import 'widgets/results_view.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/result_model.dart';
import '../../data/providers/portal_scrapper.dart';
import '../../data/providers/portal_debug.dart';
import 'login_screen.dart';
import '../../data/repositories/attendance_data.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  List<SemesterSummary> _semesters = [];
  Map<String, List<SubjectResult>> _detailsCache = {};
  String? _expandedExamNo;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = PortalApi();
      watchPortal(api.dio);
      final regno = await CredentialVault.getRegno();
      final password = await CredentialVault.getPassword();
      if (!mounted) return;
      if (regno == null || password == null) throw const PortalSessionExpired();
      final challenge = await api.captcha();
      final success = await api.login(
        regno: regno,
        password: password,
        captcha: challenge.text.toString(),
      );
      if (!mounted) return;
      if (!success) throw StateError('Portal login failed');
      _semesters = await api.fetchAllResults();
    } catch (error) {
      if (mounted) handlePortalError(context, error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleExpand(SemesterSummary sem) async {
    if (_expandedExamNo == sem.examNo) {
      setState(() => _expandedExamNo = null);
      return;
    }

    setState(() => _expandedExamNo = sem.examNo);

    if (!_detailsCache.containsKey(sem.examNo)) {
      try {
        final api = PortalApi();
        watchPortal(api.dio);
        final regno = await CredentialVault.getRegno();
        final password = await CredentialVault.getPassword();
        if (!mounted) return;
        if (regno == null || password == null)
          throw const PortalSessionExpired();
        final challenge = await api.captcha();
        final success = await api.login(
          regno: regno,
          password: password,
          captcha: challenge.text.toString(),
        );
        if (!mounted) return;
        if (!success) throw StateError('Portal login failed');
        final profile = await LocalCache.getProfile();
        final code = profile['fdegree']?.toString().trim() ?? '';
        final name = profile['degree']?.toString().trim() ?? '';
        final degree = sem.degree.isNotEmpty
            ? sem.degree
            : (code.isEmpty || name.startsWith(code) ? name : '$code - $name');
        final details = await api.fetchSemesterDetail(
          sem.examNo,
          profile['strRegno'],
          degree,
        );
        if (mounted) setState(() => _detailsCache[sem.examNo] = details);
      } catch (error) {
        if (!mounted) return;
        setState(() => _expandedExamNo = null);
        handlePortalError(context, error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        backgroundColor: c.pageBg,
        foregroundColor: c.textPrimary,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Results',
          style: AppTextStyles.appBarTitle.copyWith(color: c.textPrimary),
        ),
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? Center(
                child: CircularProgressIndicator(
                  color: c.accentGreen,
                  semanticsLabel: 'Loading results',
                ),
              )
            : ResultsView(
                semesters: _semesters,
                expandedExamNo: _expandedExamNo,
                details: _detailsCache,
                onSelect: _toggleExpand,
                onReload: () {
                  setState(() => _loading = true);
                  _load();
                },
              ),
      ),
    );
  }
}
