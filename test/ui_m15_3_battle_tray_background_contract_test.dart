import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final tray = File(
    'lib/features/home/presentation/play_screen.dart',
  ).readAsStringSync();

  test('UI-M15.3 wraps the Battle Tray route in the shared mythic backdrop', () {
    expect(tray, contains('body: MythicBackdrop('));
    expect(tray, contains('child: Container('));
  });

  test('UI-M15.3 preserves the isolated Dev Tray gradient', () {
    expect(tray, contains('decoration: widget.testTray'));
    expect(tray, contains('MythicColors.background'));
    expect(tray, contains('MythicColors.surface'));
  });
}
