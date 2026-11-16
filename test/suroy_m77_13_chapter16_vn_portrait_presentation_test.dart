import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.13 Chapter 16 VN portraits fill the panel with dedicated scene art', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(screen, contains("'assets/ui/mockup_graphics/suroy_ch16_boy_scene1_closeup.png'"));
    expect(screen, contains("'assets/ui/mockup_graphics/suroy_ch16_aswang_scene1_closeup.png'"));
    expect(screen, contains("'assets/ui/mockup_graphics/suroy_ch16_tikbalang_scene1_closeup.png'"));
    expect(screen, contains("'assets/ui/mockup_graphics/suroy_ch16_duwende_scene1_closeup.png'"));

    expect(screen, contains('SizedBox.expand('));
    expect(screen, contains('fit: BoxFit.cover'));
    expect(screen, contains('bool get _flipPortrait => false;'));

    // Court actor stays separate from VN portrait assets.
    expect(screen, contains("'assets/ui/mockup_graphics/suroy_ch16_boy_court_actor.png'"));
  });
}
