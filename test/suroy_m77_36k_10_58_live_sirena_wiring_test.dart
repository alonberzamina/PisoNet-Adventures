import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_story_access_registry.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_sirena_introduction_progress.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siquijor_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_engine.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_siquijor_sirena_progression.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

const _progression = SuroyBook1SiquijorSirenaProgression();

SuroyObjectiveState completedObjective() =>
    const SuroyObjectiveEngine()
        .begin(SuroyBook1EndgameSiquijorProfile.objective)
        .copyWith(
          status: SuroyObjectiveStatus.completed,
          heldRounds: SuroyBook1EndgameSiegeContract.requiredHoldRounds,
          round: SuroyBook1EndgameSiegeContract.requiredHoldRounds + 1,
        );

SuroyObjectivePressureState completedPressure() =>
    SuroyObjectivePressureState(
      emittedWaveIds: {
        for (final wave in SuroyBook1EndgameSiquijorProfile.pressure.waves)
          wave.id,
      },
    );

SuroyPveRuntimeState completedWaves() => SuroyPveRuntimeState(
      waves: {
        for (final wave in SuroyBook1EndgameSiquijorProfile.pressure.waves)
          wave.id: SuroyPveWaveState(
            waveId: wave.id,
            sequence: wave.sequence,
            enemyIds: const <String>{},
          ),
      },
      completedWaveIds: {
        for (final wave in SuroyBook1EndgameSiquijorProfile.pressure.waves)
          wave.id,
      },
    );

Future<void> tick(WidgetTester tester, [int frames = 100]) async {
  for (var frame = 0; frame < frames; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  test('K58 reached hold seeds Sirena and encounter owner exactly once', () {
    final party = const SuroyBook1EndgameAuthoredParty()
        .ensureSiquijorOpening(const SuroyPlayerPartyState());
    final pve = completedWaves();
    expect(
      _progression.canEnter(
        phase: SuroyBook1EndgamePhase.ch17SiquijorHoldGround,
        objective: completedObjective(),
        pressure: completedPressure(),
        pve: pve,
        party: party,
        accessibleHexes: {for (var hex = 0; hex < 30; hex++) hex},
      ),
      isTrue,
    );
    final entry = _progression.enter(
      pve: pve,
      bossSkills: const SuroyBook1BossSkillState(),
      party: party,
      accessibleHexes: {for (var hex = 0; hex < 30; hex++) hex},
      difficulty: SuroyEncounterDifficulty.hard,
    );
    final boss = entry.pve.book1Bosses[
      SuroyBook1SiquijorSirenaProgression.runtimeId
    ]!;
    final encounter = entry.bossSkills.sirenaEncounterByBoss[
      SuroyBook1SiquijorSirenaProgression.runtimeId
    ]!;
    expect(boss.boss, SuroyBook1EndgameBoss.sirena);
    expect(boss.hex, SuroyBook1EndgameSiquijorProfile.sirenaBossHex);
    expect(boss.maxHp, 170);
    expect(encounter.completedPlayerTurns, 0);
    expect(encounter.pattern.difficulty, SuroyEncounterDifficulty.hard);
    final duplicate = _progression.enter(
      pve: entry.pve,
      bossSkills: entry.bossSkills,
      party: party,
      accessibleHexes: {for (var hex = 0; hex < 30; hex++) hex},
      difficulty: SuroyEncounterDifficulty.easy,
    );
    expect(identical(duplicate.pve, entry.pve), isTrue);
    expect(identical(duplicate.bossSkills, entry.bossSkills), isTrue);
  });

  test('K58 entry rejects incomplete waves, occupied Water and wrong phase', () {
    final party = const SuroyBook1EndgameAuthoredParty()
        .ensureSiquijorOpening(const SuroyPlayerPartyState());
    for (final phase in <SuroyBook1EndgamePhase?>[
      null,
      SuroyBook1EndgamePhase.ch16SiquijorReturn,
      SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
    ]) {
      expect(_progression.canEnter(
        phase: phase,
        objective: completedObjective(),
        pressure: completedPressure(),
        pve: completedWaves(),
        party: party,
        accessibleHexes: {for (var hex = 0; hex < 30; hex++) hex},
      ), isFalse);
    }
    expect(_progression.canEnter(
      phase: SuroyBook1EndgamePhase.ch17SiquijorHoldGround,
      objective: completedObjective(),
      pressure: const SuroyObjectivePressureState(),
      pve: completedWaves(),
      party: party,
      accessibleHexes: {for (var hex = 0; hex < 30; hex++) hex},
    ), isFalse);
    expect(_progression.canEnter(
      phase: SuroyBook1EndgamePhase.ch17SiquijorHoldGround,
      objective: completedObjective(),
      pressure: completedPressure(),
      pve: completedWaves(),
      party: party,
      accessibleHexes: {
        for (var hex = 0; hex < 30; hex++)
          if (hex != SuroyBook1EndgameSiquijorProfile.sirenaBossHex) hex,
      },
    ), isFalse);
    final occupiedParty = const SuroyPlayerPartyRuntime().move(
      state: party,
      runtimeId: party.activeBeings.first.runtimeId,
      destinationHex: SuroyBook1EndgameSiquijorProfile.sirenaBossHex,
    );
    expect(_progression.canEnter(
      phase: SuroyBook1EndgamePhase.ch17SiquijorHoldGround,
      objective: completedObjective(),
      pressure: completedPressure(),
      pve: completedWaves(),
      party: occupiedParty,
      accessibleHexes: {for (var hex = 0; hex < 30; hex++) hex},
    ), isFalse);
  });

  test('K58 Sirena phase keeps full Chapter17 Court access', () {
    final definition = const SuroyBook1EndgamePhaseCatalog().definitionFor(
      SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
    );
    final campaign = const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
      campaign: const SuroyCampaignState(
        campaignId: 'suroy_story',
        currentChapterId: 'chapter_17',
        currentStoryNodeId: 'book1_endgame_siquijor_hold',
      ),
      phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
    );
    final access = const SuroyBook1StoryAccessRegistry().resolve(
      mapId: definition.mapId,
      campaign: campaign,
    );
    expect(access.accessibleHexes, hasLength(30));
    expect(access.accessibleHexes,
        contains(SuroyBook1EndgameSiquijorProfile.sirenaBossHex));
  });

  testWidgets('K58 canonical Sirena QA has Song then Surge recoil',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({'sentinel': 'keep'});
    await tester.pumpWidget(const MaterialApp(
      home: SuroyAdventureHexMapScreen(
        mapId: 'siquijor',
        storyFacing: true,
        qaPreset: SuroyEndgameQaPreset.canonicalPhase,
        qaCanonicalPhase: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
      ),
    ));
    await tick(tester);
    expect(
      find.byKey(const Key('k10581_sirena_court_introduction')),
      findsOneWidget,
    );
    for (var line = 0;
        line < SuroySirenaIntroductionProgress.lineCount;
        line++) {
      await tester.tap(find.byKey(const Key('k10581_face_sirena')));
      await tick(tester, 12);
    }
    await tick(tester, 24);
    expect(
      find.byKey(const Key('k10581_sirena_court_introduction')),
      findsNothing,
    );
    final hud = tester.widget<SuroyPixelCombatHud>(
      find.byType(SuroyPixelCombatHud),
    );
    expect(hud.objectiveTitle, 'Sirena');
    final initial = {
      for (final being in tester
          .widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt))
          .beings
          .where((being) => being.ownerId == 'player_a'))
        being.instanceId: being.hp,
    };
    hud.onPass!();
    await tick(tester);
    final afterSongBeings = tester
        .widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt))
        .beings
        .where((being) => being.ownerId == 'player_a')
        .toList();
    final afterSong = {
      for (final being in afterSongBeings)
        being.instanceId: being.hp,
    };
    expect(afterSong, initial);
    expect(afterSongBeings.every((being) => being.recoilPulse == 0), isTrue);
    tester.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud)).onPass!();
    await tick(tester);
    final afterSurge = tester
        .widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt))
        .beings
        .where((being) => being.ownerId == 'player_a');
    // A 50-damage Surge exceeds the existing 30 HP Kapre new-round aura.
    // Verify both hit feedback and lasting HP loss through the real Court caller.
    expect(
      afterSurge.any((being) => being.recoilPulse > 0),
      isTrue,
    );
    expect(afterSurge.any((being) => being.hp < initial[being.instanceId]!), isTrue);
    expect((await SharedPreferences.getInstance()).getKeys(), {'sentinel'});
    await tester.pumpWidget(const SizedBox.shrink());
    await tick(tester, 2);
  });

  test('K58 Court caller retains the authored Sirena runtime wiring', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    expect(source, contains('const SuroySirenaBossCombat().resolve('));
    expect(source, contains('completedPlayerTurns + 1'));
    expect(source, contains('_usesSiquijorSirenaBossRound'));
    expect(
      source,
      contains("SuroySirenaBossAction.surge => 'sirena_water_lash'"),
    );
  });
}
