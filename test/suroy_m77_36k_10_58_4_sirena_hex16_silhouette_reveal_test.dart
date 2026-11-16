import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siquijor_profile.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_siquijor_sirena_progression.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> tick(WidgetTester tester, [int frames = 20]) async {
  for (var frame = 0; frame < frames; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  test('K.10.58.4 authors visible Hex 16 and its complete left region', () {
    expect(
      SuroyHexRules.displayNumber(
        SuroyBook1EndgameSiquijorProfile.sirenaBossHex,
      ),
      16,
    );
    expect(
      SuroyBook1EndgameSiquijorProfile.sirenaIntroductionRevealHexes
          .map(SuroyHexRules.displayNumber)
          .toSet(),
      <int>{
        1, 2, 3, 4, 5, 6,
        11, 12, 13, 14, 15, 16,
        21, 22, 23, 24, 25, 26,
      },
    );
  });

  test('K.10.58.4 reveal remains presentation-only', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final start = screen.indexOf('Future<void> _advanceSirenaIntroduction()');
    final end = screen.indexOf('  bool get _canEnterSiquijorSirena', start);
    expect(start, isNonNegative);
    expect(end, greaterThan(start));
    final owner = screen.substring(start, end);
    expect(owner, contains('_sirenaIntroductionRevealPlaying'));
    expect(owner, contains('_sirenaIntroductionRevealComplete'));
    expect(owner, isNot(contains('useFlashFlood')));
    expect(owner, isNot(contains('waterHexes')));
    expect(owner, isNot(contains('_pveState =')));
    expect(owner, isNot(contains('_combatTurn =')));
    expect(owner, isNot(contains('_endgameActionsRemaining')));
  });

  testWidgets(
      'normal intro withholds Sirena, then spawns her while water clears left fog',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sentinel': 'keep',
    });
    await tester.pumpWidget(const MaterialApp(
      home: SuroyAdventureHexMapScreen(
        mapId: 'siquijor',
        storyFacing: true,
        encounterDifficulty: SuroyEncounterDifficulty.normal,
        qaPreset: SuroyEndgameQaPreset.canonicalPhase,
        qaCanonicalPhase: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
      ),
    ));
    await tick(tester, 100);

    expect(find.byKey(const Key('k10584_sirena_silhouette')), findsOneWidget);
    expect(
      tester
          .widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt))
          .beings
          .where(
            (being) =>
                being.instanceId ==
                SuroyBook1SiquijorSirenaProgression.runtimeId,
          ),
      isEmpty,
    );

    for (var line = 0; line < 3; line++) {
      await tester.tap(find.byKey(const Key('k10581_face_sirena')));
      await tick(tester, 12);
    }
    expect(find.text('TAP TO REVEAL SIRENA'), findsOneWidget);
    await tester.tap(find.byKey(const Key('k10581_face_sirena')));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byKey(const Key('k10584_sirena_silhouette')), findsNothing);
    expect(find.byKey(const Key('k10584_intro_water_reveal')), findsOneWidget);
    expect(find.byKey(const Key('k10584_sirena_fog_reveal')), findsOneWidget);
    expect(find.byKey(const Key('k10583_intro_flash_flood')), findsNothing);
    final spawned = tester
        .widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt))
        .beings
        .singleWhere(
          (being) =>
              being.instanceId ==
              SuroyBook1SiquijorSirenaProgression.runtimeId,
        );
    expect(SuroyHexRules.displayNumber(spawned.hex), 16);

    await tick(tester, 30);
    expect(
      find.byKey(const Key('k10581_sirena_court_introduction')),
      findsNothing,
    );
    expect(
      tester
          .widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt))
          .beings
          .where(
            (being) =>
                being.instanceId ==
                SuroyBook1SiquijorSirenaProgression.runtimeId,
          ),
      hasLength(1),
    );
    expect((await SharedPreferences.getInstance()).getKeys(), {'sentinel'});
  });
}
