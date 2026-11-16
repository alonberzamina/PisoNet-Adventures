import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.9 Scene 1 architecture remains intact while Scene 2 reveals Kapre', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      screen,
      contains("'assets/ui/mockup_graphics/suroy_ch16_boy_court_actor.png'"),
    );
    expect(
      screen,
      contains("'assets/ui/mockup_graphics/suroy_ch16_boy_scene1_closeup.png'"),
    );
    expect(
      screen,
      contains("'assets/ui/mockup_graphics/suroy_ch16_aswang_scene1_closeup.png'"),
    );
    expect(
      screen,
      contains("'assets/ui/mockup_graphics/suroy_ch16_tikbalang_scene1_closeup.png'"),
    );
    expect(
      screen,
      contains("'assets/ui/mockup_graphics/suroy_ch16_duwende_scene1_closeup.png'"),
    );

    expect(screen, contains("2 => 'Something is wrong.'"));
    expect(screen, contains("3 => 'The forest knows before we do.'"));
    expect(screen, contains("4 => 'Even the small ones have gone silent.'"));

    expect(screen, contains('being.kind != SuroyPlayerBeingKind.kapre ||'));
    expect(screen, contains('_chapter16QaBeat >= 12'));
    expect(screen, contains('class _Chapter16Scene1PortraitFrame extends StatelessWidget'));
    expect(screen, contains('fit: BoxFit.cover'));
  });
}
