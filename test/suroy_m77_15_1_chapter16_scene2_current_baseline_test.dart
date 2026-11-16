import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.15.1 Chapter 16 Scene 2 follows the approved Siquijor escalation', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('if (_chapter16QaBeat >= 16) return;'));
    expect(source, contains('_chapter16QaBeat >= 12'));

    expect(source, contains("'SOMETHING MOVES BENEATH THE QUIET'"));
    expect(source, contains("7 => 'Then the island went completely still.'"));
    expect(source, contains("8 => 'Stay close.'"));
    expect(source, contains("9 => 'This is not the forest.'"));
    expect(source, contains("10 => 'They are hiding.'"));
    expect(source, contains("12 => 'Don’t move.'"));
    expect(source, contains("12 => '…This isn’t mine.'"));
    expect(
      source,
      contains(
        "14 => 'The ground vanished before anyone could take a step.'",
      ),
    );

    expect(
      source,
      contains("key: const Key('m77_15_scene2_displacement_blackout')"),
    );
    expect(
      source,
      contains("key: const Key('m77_15_scene2_complete_black')"),
    );
    // M77.19 approved continuous handoff: no second scene-start click/card.
    expect(source, isNot(contains("'BEGIN SCENE 2'")));
    // M77.20: beat 5 is now the actual automatic pan/shake transition.
    expect(source, contains("if (beat == 5)"));
    expect(
      source,
      contains("transitionKeyPrefix: 'm77_20_scene1_scene2'"),
    );
    expect(source, contains('6 => 1400'));
    expect(source, contains("key: Key('m77_19_scene_bridge_\$beat')"));
  });

  test('M77.15.1 keeps the first displacement unexplained', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    final start =
        source.indexOf('class _Chapter16Scene1OpeningCutscene extends StatefulWidget');
    final end = source.indexOf('class _Chapter16Scene1PortraitFrame');
    expect(start, greaterThanOrEqualTo(0));
    expect(end, greaterThan(start));

    final cutscene = source.substring(start, end).toLowerCase();

    expect(cutscene, isNot(contains('teleport coin')));
    expect(cutscene, isNot(contains('teleportcoin')));
    expect(cutscene, isNot(contains('summoning device')));
    expect(cutscene, isNot(contains('portal')));
  });

  test('M77.15.1 preserves compact mobile landscape VN behavior', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('final compactLandscape = viewport.height < 500;'));
    expect(source, contains('(viewport.width * .26).clamp(150.0, 210.0)'));
    expect(source, contains('final portraitTop = compactLandscape'));
    expect(source, contains('final portraitBottom = compactLandscape'));
    expect(source, contains('SingleChildScrollView('));
    expect(source, contains('fit: BoxFit.cover'));
  });
}
