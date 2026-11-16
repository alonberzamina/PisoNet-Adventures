import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.6 Scene 1 VN opening survives Scene 2 extension', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(screen, contains('if (_chapter16QaBeat >= 16) return;'));
    expect(screen, contains("2 || 8 => 'ASWANG'"));
    expect(screen, contains("3 || 9 => 'TIKBALANG'"));
    expect(screen, contains("4 || 10 => 'DUWENDE'"));
    expect(screen, contains('2 || 8 => _chapter16AswangVnAsset'));
    expect(screen, contains('3 || 9 => _chapter16TikbalangVnAsset'));
    expect(screen, contains('4 || 10 => _chapter16DuwendeVnAsset'));
    expect(
      screen,
      contains(
        "'The sea had been restless since morning. By afternoon, even the spirits had grown quiet.'",
      ),
    );
    expect(screen, isNot(contains('m77_7_scene1_approved_rugged_boy')));
  });
}
