import 'package:bunk_analysis/utils/update_alert.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('older and equivalent releases do not trigger the dialog', () {
    for (final tag in ['v1.1.1', '2.0', '2.0.0', 'v2.0.0+4', 'invalid']) {
      expect(UpdateService.isNewerRelease(tag, '2.0.0'), isFalse, reason: tag);
    }
  });

  test('compares release components numerically', () {
    expect(UpdateService.isNewerRelease('v2.0.1', '2.0.0'), isTrue);
    expect(UpdateService.isNewerRelease('2.10.0', '2.9.0'), isTrue);
    expect(UpdateService.isNewerRelease('3.0.0', '2.10.1'), isTrue);
  });
}
