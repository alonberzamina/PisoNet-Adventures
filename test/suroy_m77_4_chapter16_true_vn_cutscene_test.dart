import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.4 true VN architecture remains intact through Scene 2', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(screen, contains('class _Chapter16Scene1OpeningCutscene'));
    expect(screen, contains('class _Chapter16Scene1CourtPrelude'));
    expect(screen, contains('class _Chapter16Scene1PortraitFrame'));
    expect(
      screen,
      contains("'assets/ui/mockup_graphics/suroy_ch16_boy_scene1_closeup.png'"),
    );
    expect(screen, contains("'CHAPTER 16 · SIQUIJOR'"));
    expect(screen, contains("key: const Key('m77_10_scene1_ocean_to_party_pan')"));
    expect(screen, contains("key: const Key('m77_10_scene1_boy_display_hex12')"));
    expect(screen, contains('final x = -travel * (1 - panProgress.clamp(0.0, 1.0));'));
    expect(screen, contains('SuroyPlayerBeingKind.kapre,\n          8,'));
    expect(screen, contains('if (_chapter16QaBeat >= 16) return;'));
    expect(screen, isNot(contains('Teleport Coin')));
  });
}
