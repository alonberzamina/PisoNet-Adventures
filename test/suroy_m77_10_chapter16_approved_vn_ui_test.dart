import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.10 approved VN UI remains the Scene 1/2 presentation foundation', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    for (final asset in <String>[
      "'assets/ui/mockup_graphics/suroy_ch16_boy_scene1_closeup.png'",
      "'assets/ui/mockup_graphics/suroy_ch16_aswang_scene1_closeup.png'",
      "'assets/ui/mockup_graphics/suroy_ch16_tikbalang_scene1_closeup.png'",
      "'assets/ui/mockup_graphics/suroy_ch16_duwende_scene1_closeup.png'",
    ]) {
      expect(screen, contains(asset));
    }

    expect(screen, contains("1 || 7 || 14 => 'NARRATOR'"));
    expect(screen, contains("2 || 8 => 'ASWANG'"));
    expect(screen, contains("3 || 9 => 'TIKBALANG'"));
    expect(screen, contains("4 || 10 => 'DUWENDE'"));
    expect(screen, contains("3 => 'The forest knows before we do.'"));
    expect(screen, contains("4 => 'Even the small ones have gone silent.'"));
    expect(screen, contains('1 || 7 || 14 => _chapter16BoyNarrationVnAsset'));
    expect(screen, contains('2 || 8 => _chapter16AswangVnAsset'));
    expect(screen, contains('3 || 9 => _chapter16TikbalangVnAsset'));
    expect(screen, contains('4 || 10 => _chapter16DuwendeVnAsset'));
    expect(screen, contains('_Chapter16Scene1PortraitFrame'));
    expect(screen, contains('fit: BoxFit.cover'));
    expect(screen, contains("const String _chapter16CourtBoyAsset ="));
    expect(
      screen,
      contains("'assets/ui/mockup_graphics/suroy_ch16_boy_court_actor.png'"),
    );
    expect(screen, contains("key: const Key('m77_10_scene1_boy_display_hex12')"));
  });
}
