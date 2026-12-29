import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';

class UpdateService {
  static bool isNewerRelease(String latest, String installed) {
    final format = RegExp(r'^[vV]?(\d+)\.(\d+)(?:\.(\d+))?(?:\+\d+)?$');
    final release = format.firstMatch(latest.trim());
    final current = format.firstMatch(installed.trim());
    if (release == null || current == null) return false;

    for (var i = 1; i <= 3; i++) {
      final next = int.tryParse(release[i] ?? '0');
      final existing = int.tryParse(current[i] ?? '0');
      if (next == null || existing == null) return false;
      if (next != existing) return next > existing;
    }
    return false;
  }

  static Future<Map<String, dynamic>?> checkForUpdates() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();

      final currentVersion = packageInfo.version;

      final response = await Dio().get(
        'https://api.github.com/repos/devdat2021/NSync/releases/latest',
      );

      final latestVersion = response.data['tag_name']
          .toString()
          .trim()
          .replaceFirst(RegExp(r'^[vV]'), '');

      final releaseNotes = response.data['body'] ?? '';

      final releaseUrl = response.data['html_url'];

      if (isNewerRelease(latestVersion, currentVersion)) {
        return {
          'latestVersion': latestVersion,
          'releaseNotes': releaseNotes,
          'releaseUrl': releaseUrl,
        };
      }

      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }
}
