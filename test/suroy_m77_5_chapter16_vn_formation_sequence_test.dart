import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.5 authored formation remains exact while Kapre joins at shield beat', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(screen, contains('// display 2 -> internal 5; display 11 -> 2; display 22 -> 1;'));
    expect(
      screen,
      contains('// display 13 -> 8. The Boy is a cutscene actor on display 12 -> internal 3.'),
    );
    expect(screen, contains('SuroyPlayerBeingKind.aswang,\n          5,'));
    expect(screen, contains('SuroyPlayerBeingKind.duwende,\n          2,'));
    expect(screen, contains('SuroyPlayerBeingKind.tikbalang,\n          1,'));
    expect(screen, contains('SuroyPlayerBeingKind.kapre,\n          8,'));
    expect(screen, contains('static const int _boyCourtHex = 3;'));
    expect(screen, contains("key: const Key('m77_10_scene1_boy_display_hex12')"));
    expect(screen, contains("key: const Key('m77_10_scene1_actual_siquijor_map')"));
    expect(screen, contains('being.kind != SuroyPlayerBeingKind.kapre ||'));
    expect(screen, contains('_chapter16QaBeat >= 12'));
    expect(screen, contains('summonOnMount: false,'));
    expect(screen, contains('if (_chapter16QaBeat >= 16) return;'));
    expect(screen, isNot(contains('Teleport Coin')));
  });
}
