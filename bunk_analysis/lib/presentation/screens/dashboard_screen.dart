import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../screens/login_screen.dart';
import '../../core/security/credential_vault.dart';
import '../../navbar.dart';
import '../../data/repositories/attendance_data.dart';
import '../../data/models/course_attendance.dart';
import 'widgets/home_view.dart';
import 'profile.dart';
import 'results.dart';
import 'materials.dart';
import '../../data/providers/portal_scrapper.dart';
import '../../utils/analytics.dart';
import '../../utils/update_alert.dart';

List<CourseData> _Courses = [];

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.title});
  final String title;

  @override
  State<HomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<HomePage> {
  String regno = '';
  String userName = '';
  String? photoUrl;
  String email = '';
  String usn = '';
  bool _loading = true;
  DateTime? lastUpdate;

  @override
  void initState() {
    super.initState();
    _loadprofile();
    _loadAttendance();
    _checkForUpdates();
  }

  Future<void> _checkForUpdates() async {
    final update = await UpdateService.checkForUpdates();

    if (!mounted || update == null) return;

    _showUpdateDialog(update);
  }

  Future<void> _loadAttendance({bool force = false}) async {
    final cache = LocalCache();
    final shouldRefresh = await cache.shouldRefreshAttendance();

    if (force || shouldRefresh) {
      // your existing API call that saves via LocalCache.saveAttendance(...)
      await _fetchAndSaveAttendance();
      if (!force) await AnalyticsService.logAttendanceRefresh(forced: false);
    }

    final update = await LocalCache.getAttendanceLastUpdated();
    final courses = await LocalCache.getParsedCourses();
    if (!mounted) return;
    setState(() {
      _Courses = courses;
      _loading = false;
      lastUpdate = update;
    });
  }

  void _showUpdateDialog(Map<String, dynamic> update) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('NSync ${update["latestVersion"]} Available'),

        content: SingleChildScrollView(child: Text(update["releaseNotes"])),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Later'),
          ),

          TextButton(
            onPressed: () async {
              final uri = Uri.parse(update["releaseUrl"]);

              await launchUrl(uri, mode: LaunchMode.externalApplication);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _loadprofile() async {
    final value = await CredentialVault.getRegno();
    final profile = await LocalCache.getProfile();
    if (!mounted) return;
    setState(() {
      regno = value ?? '';
      userName = profile != null ? profile["fname"] ?? 'XXX' : 'XXX';
      photoUrl = profile?['photopath']?.toString().trim();
      email = profile != null
          ? profile["strEmail"] ?? 'Error'
          : 'Not Displayed';
      usn = profile != null ? profile["strRegno"] ?? 'Error' : 'Not Displayed';
    });
  }

  Future<void> _fetchAndSaveAttendance() async {
    if (!mounted) return;
    final api = PortalApi();
    try {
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
      final attendance = await api.fetchAttendance();
      if (mounted && !_loggingOut) await LocalCache.saveAttendance(attendance);
    } catch (error) {
      if (mounted) handlePortalError(context, error);
    }
  }

  bool _loggingOut = false;
  void _handleLogout() async {
    _loggingOut = true;
    await AnalyticsService.logLogout();
    Navigator.of(context).pop();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Logging off..')));
    await CredentialVault.clearCredentials();
    await LocalCache.clearCache();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  String _lastUpdatedLabel() {
    if (lastUpdate == null) return 'never synced';
    final diff = DateTime.now().difference(lastUpdate!).inMinutes;
    if (diff < 1) return 'updated just now';
    if (diff == 1) return 'updated 1 min ago';
    return 'updated $diff mins ago';
  }

  @override
  Widget build(BuildContext context) {
    return AppTabs(
      pageBuilder: (tab, select) => switch (tab) {
        AppTab.home => HomeView(
          name: userName,
          photoUrl: photoUrl,
          courses: _Courses,
          loading: _loading,
          updated: _lastUpdatedLabel(),
          onProfile: () => select(AppTab.profile),
          onResources: () => select(AppTab.resources),
          onRefresh: () async {
            await AnalyticsService.logAttendanceRefresh(forced: true);
            await _loadAttendance(force: true);
          },
        ),
        AppTab.resources =>
          _loading
              ? const Center(child: CircularProgressIndicator())
              : ResourcesView(
                  courseNames: _Courses.map((course) => course.name).toList(),
                ),
        AppTab.results => const ResultsScreen(),
        AppTab.profile => ProfileScreen(onLogout: _handleLogout),
      },
    );
  }
}
