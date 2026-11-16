import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.2 first displacement remains mysterious under Scene 2', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(screen, contains('chapter16SiquijorLeviathan'));
    expect(screen, contains('class _Chapter16Scene1OpeningCutscene'));
    expect(screen, contains("2 || 8 => 'ASWANG'"));
    expect(screen, contains("3 || 9 => 'TIKBALANG'"));
    expect(screen, contains("4 || 10 => 'DUWENDE'"));
    expect(screen, contains('if (_chapter16QaBeat >= 16) return;'));
    expect(screen, isNot(contains('_Chapter16TeleportCoinInsert')));
    expect(screen, isNot(contains('_Chapter16TeleportCoinPainter')));
    expect(screen, isNot(contains('Teleport Coin')));
  });
}
