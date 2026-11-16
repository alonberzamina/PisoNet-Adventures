import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.12.1 Chapter 16 uses dedicated VN close-ups separate from court assets', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains("'assets/ui/mockup_graphics/suroy_ch16_boy_scene1_closeup.png'"));
    expect(source, contains("'assets/ui/mockup_graphics/suroy_ch16_aswang_scene1_closeup.png'"));
    expect(source, contains("'assets/ui/mockup_graphics/suroy_ch16_tikbalang_scene1_closeup.png'"));
    expect(source, contains("'assets/ui/mockup_graphics/suroy_ch16_duwende_scene1_closeup.png'"));

    expect(source, isNot(contains("'assets/beings/balat_kayo/balat_kayo_right.png'")));
    expect(source, isNot(contains("'assets/ui/mockup_graphics/suroy_ch16_tikbalang_proud_vn.png'")));
    expect(source, isNot(contains("'assets/ui/mockup_graphics/suroy_ch16_duwende_vn.png'")));

    expect(source, contains('fit: BoxFit.cover'));
    expect(source, contains('double get _portraitScale => 1.0;'));
    expect(source, contains("const String _chapter16CourtBoyAsset ="));
    expect(source, contains("'assets/ui/mockup_graphics/suroy_ch16_boy_court_actor.png'"));
  });

  test('M77.12.1 close-up asset files exist', () {
    for (final path in <String>[
      'assets/ui/mockup_graphics/suroy_ch16_boy_scene1_closeup.png',
      'assets/ui/mockup_graphics/suroy_ch16_aswang_scene1_closeup.png',
      'assets/ui/mockup_graphics/suroy_ch16_tikbalang_scene1_closeup.png',
      'assets/ui/mockup_graphics/suroy_ch16_duwende_scene1_closeup.png',
    ]) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });
}
