import 'dart:html' as html;

bool get isAndroidWeb {
  final userAgent = html.window.navigator.userAgent.toLowerCase();
  return userAgent.contains('android');
}
