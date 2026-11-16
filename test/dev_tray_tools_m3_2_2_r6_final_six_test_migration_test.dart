
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('R6 preserves approved M3.2.2 production architecture', () {
    final play = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    for (final token in <String>[
      'DEV BUILD ONLY',
      'TEST TRAY FORMAT',
      'TEST MATCH SETTINGS',
      'TEST TRAY CHECK',
      'BEGIN TEST DULA',
      'DevTestTrayStore.trayForLimit(_devTrayLimit)',
      'final AffinityEffectType _affinityEffectType=AffinityEffectType.type1;',
    ]) {
      expect(play, contains(token), reason: token);
    }
  });

  test('R6 leaves normal Battle Tray branch intact', () {
    final play = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    expect(play, contains('if (!widget.testTray) {'));
    expect(play, contains("'TRAY FORMAT'"));
    expect(play, contains("'SUMMONING DEVICE'"));
    expect(play, contains("'OPEN COLLECTION'"));
    expect(play, contains("'SAVE ACTIVE BATTLE TRAY'"));
  });
}
