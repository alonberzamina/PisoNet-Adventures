import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M29.1 preserves literal Settings Baybayin contracts', () {
    final source = File(
      'lib/features/home/presentation/settings_screen.dart',
    ).readAsStringSync();

    expect(source, contains('ᜀᜃ᜔ᜐᜒᜐ᜔'));
    expect(source, contains('ᜃᜓᜈ᜔ᜆ᜔ᜇᜓᜎ᜔'));
    expect(source, contains("title: 'SETTINGS'"));
    expect(source, contains('class ControlsReferenceScreen'));
    expect(source, contains('class AccessibilitySettingsScreen'));
  });
}
