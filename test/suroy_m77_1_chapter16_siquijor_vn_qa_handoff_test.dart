import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.1 Chapter 16 Siquijor QA handoff survives Scene 2 extension', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(screen, contains('chapter16SiquijorLeviathan'));
    expect(screen, contains("'chapter16_aswang'"));
    expect(screen, contains('SuroyPlayerBeingKind.duwende,\n          2,'));
    expect(screen, contains('SuroyPlayerBeingKind.tikbalang,\n          1,'));
    expect(screen, contains('SuroyPlayerBeingKind.kapre,\n          8,'));
    expect(screen, contains('currentHex: 3'));
    expect(screen, contains("key: const Key('m77_10_scene1_boy_display_hex12')"));
    expect(screen, contains('if (_chapter16QaBeat >= 16) return;'));
    expect(screen, isNot(contains('_Chapter16TeleportCoinInsert')));
  });
}
