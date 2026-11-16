
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PLAY exposes approved modes and development-only test tray', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    expect(source, contains("title: 'DULA'"));
    expect(source, contains("title: 'DULA VS AI'"));
    expect(source, contains("title: 'SUROY'"));
    expect(source, contains("title: 'HOW TO PLAY'"));
    expect(source, contains('DeveloperTrayEntry.visible'));
    expect(source, contains('const DevTrayHubScreen()'));
    final approved = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(approved, contains('const TrayScreen(testTray: true)'));
  });
}
