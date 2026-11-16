import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_sirena_introduction_progress.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siquijor_profile.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_sirena_court_introduction.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_siquijor_sirena_progression.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';

Future<void> tick(WidgetTester tester, [int frames = 20]) async {
  for (var frame = 0; frame < frames; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> openSirena(
  WidgetTester tester,
  SuroyEncounterDifficulty difficulty,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(1280, 720);
  SharedPreferences.setMockInitialValues(<String, Object>{'sentinel': 'keep'});
  await tester.pumpWidget(MaterialApp(
    home: SuroyAdventureHexMapScreen(
      mapId: 'siquijor',
      storyFacing: true,
      encounterDifficulty: difficulty,
      qaPreset: SuroyEndgameQaPreset.canonicalPhase,
      qaCanonicalPhase: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
    ),
  ));
  await tick(tester, 100);
}

void main() {
  test('K.10.58.3 uses only live Court Beings and anchored bubbles', () {
    expect(SuroySirenaCourtDialogueOverlay.speakers,
        <String>['ASWANG', 'SIRENA', 'ASWANG', 'SIRENA']);
    expect(SuroySirenaCourtDialogueOverlay.dialogue, hasLength(4));
    final source = File(
      'lib/features/suroy/presentation/suroy_sirena_court_introduction.dart',
    ).readAsStringSync();
    expect(source, contains("Key('k10584_sirena_silhouette')"));
    expect(source, isNot(contains('PageView')));
    expect(source, isNot(contains('showGeneralDialog')));
    expect(source, contains('speakerHex'));
    expect(source, contains("Key('k10583_sirena_being_message_bubble')"));
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    expect(screen, contains('sceneFocusHex:'));
  });

  test('K.10.58.3 flood finale is presentation-only', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final start = screen.indexOf('Future<void> _advanceSirenaIntroduction()');
    final end = screen.indexOf('  bool get _canEnterSiquijorSirena', start);
    expect(start, isNonNegative);
    expect(end, greaterThan(start));
    final owner = screen.substring(start, end);
    expect(owner, contains("'sirena_water_lash'"));
    expect(owner, contains('_sirenaIntroductionFlashFloodEnabled'));
    expect(screen, contains('SuroyEncounterDifficulty.hard'));
    expect(owner, isNot(contains('useFlashFlood')));
    expect(owner, isNot(contains('flashFloodBySirenaId')));
    expect(owner, isNot(contains('damage')));
    expect(owner, isNot(contains('_consumePlayerAttackAction')));
    expect(owner, isNot(contains('completedPlayerTurns')));
  });

  testWidgets('hard intro ends with Flash Flood without changing battle truth',
      (tester) async {
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await openSirena(tester, SuroyEncounterDifficulty.hard);

    expect(find.text('ASWANG'), findsOneWidget);
    expect(find.byKey(const Key('k10583_sirena_being_message_bubble')),
        findsOneWidget);
    expect(find.byType(SuroyPixelCourt), findsOneWidget);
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
    expect(find.text('Sirena'), findsNothing);

    for (var line = 0; line < 3; line++) {
      await tester.tap(find.byKey(const Key('k10581_face_sirena')));
      await tick(tester, 12);
    }
    expect(find.text('SIRENA'), findsOneWidget);
    expect(find.text('TAP TO CALL THE FLOOD'), findsOneWidget);

    final beforeHud = tester.widget<SuroyPixelCombatHud>(
      find.byType(SuroyPixelCombatHud),
    );
    await tester.tap(find.byKey(const Key('k10581_face_sirena')));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(const Key('k10584_intro_water_reveal')), findsOneWidget);
    expect(find.byKey(const Key('k10584_sirena_fog_reveal')), findsOneWidget);
    final revealBoss = tester
        .widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt))
        .beings
        .singleWhere(
          (being) =>
              being.instanceId ==
              SuroyBook1SiquijorSirenaProgression.runtimeId,
        );
    expect(revealBoss.hex, SuroyBook1EndgameSiquijorProfile.sirenaBossHex);
    expect(SuroyHexRules.displayNumber(revealBoss.hex), 16);

    await tick(tester, 29);
    expect(find.byKey(const Key('k10583_intro_flash_flood')), findsOneWidget);
    final floodBoss = tester
        .widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt))
        .beings
        .singleWhere(
          (being) =>
              being.instanceId ==
              SuroyBook1SiquijorSirenaProgression.runtimeId,
        );
    expect(floodBoss.attackId, 'sirena_water_lash');
    expect(floodBoss.attackPulse, greaterThan(revealBoss.attackPulse));
    expect(floodBoss.hp, revealBoss.hp);
    expect(floodBoss.hex, revealBoss.hex);

    await tick(tester, 30);
    expect(
      find.byKey(const Key('k10581_sirena_court_introduction')),
      findsNothing,
    );
    final afterHud = tester.widget<SuroyPixelCombatHud>(
      find.byType(SuroyPixelCombatHud),
    );
    final afterCourt = tester.widget<SuroyPixelCourt>(
      find.byType(SuroyPixelCourt),
    );
    expect(
      afterCourt.beings.where(
        (being) =>
            being.instanceId ==
            SuroyBook1SiquijorSirenaProgression.runtimeId,
      ),
      hasLength(1),
      reason: 'The completed Hex-16-to-left reveal must keep Sirena visible.',
    );
    expect(afterHud.round, beforeHud.round);
    expect(afterHud.actionsRemaining, beforeHud.actionsRemaining);
    expect((await SharedPreferences.getInstance()).getKeys(), {'sentinel'});
  });

  testWidgets('normal intro begins battle without the flood finale',
      (tester) async {
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await openSirena(tester, SuroyEncounterDifficulty.normal);
    for (var line = 0;
        line < SuroySirenaIntroductionProgress.lineCount;
        line++) {
      await tester.tap(find.byKey(const Key('k10581_face_sirena')));
      await tick(tester, 12);
    }
    expect(find.byKey(const Key('k10584_intro_water_reveal')), findsOneWidget);
    expect(find.byKey(const Key('k10583_intro_flash_flood')), findsNothing);
    await tick(tester, 24);
    expect(
      find.byKey(const Key('k10581_sirena_court_introduction')),
      findsNothing,
    );
  });
}
