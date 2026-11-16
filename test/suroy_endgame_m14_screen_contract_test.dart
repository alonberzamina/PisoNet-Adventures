import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M14 screen presents story HUD and hides developer controls by default', () {
    final s = File(
      'lib/features/suroy/presentation/suroy_endgame_court_screen.dart',
    ).readAsStringSync();

    expect(s.contains("Key('m14_story_hud')"), isTrue);
    expect(s.contains("Key('m14_debug_toggle')"), isTrue);
    expect(s.contains("Key('m14_debug_panel')"), isTrue);
    expect(s.contains("'BEGIN TRIBUTE SUMMON'"), isTrue);
    expect(s.contains("'FORCE FAILURE'"), isTrue);
    expect(s.contains('if (debugHud)'), isTrue);
  });
}
