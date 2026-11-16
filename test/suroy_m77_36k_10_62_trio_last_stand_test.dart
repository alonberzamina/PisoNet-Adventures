import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_trio_last_stand_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_kapre_defeat_cinematic.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_trio_last_stand.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_kapre_defeat_progress.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_trio_last_stand_progress.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_turn_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_state.dart';

const _factory = SuroyBook1TrioLastStandFactory();
const _phase = SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand;

SuroyCampaignState sourceCampaign() =>
    const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
      campaign: const SuroyCampaignState(
        campaignId: 'suroy_story',
        currentChapterId: 'chapter_17',
        currentStoryNodeId: 'book1_endgame_siquijor_hold',
        storyFlags: <String>{'keep.flag'},
      ),
      phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated,
    );

SuroyPlayerPartyState reachedParty() =>
    const SuroyBook1EndgameAuthoredParty().ensureSiquijorOpening(
      const SuroyPlayerPartyState(),
    );

SuroyBook1EndgameDecodedRuntimeState reachedRuntime() {
  final party = reachedParty();
  return SuroyBook1EndgameDecodedRuntimeState(
    canonicalPhaseId:
        SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated.name,
    mapId: SuroyBook1MapIds.siquijor,
    traySignature: 'trio.last.stand.tray',
    objective: null,
    pressure: const SuroyObjectivePressureState(
      emittedWaveIds: <String>{
        'book1.endgame.siquijor.wave.1',
        'book1.endgame.siquijor.wave.2',
        'book1.endgame.siquijor.wave.3',
      },
    ),
    pveRuntime: const SuroyPveRuntimeState(nextRuntimeOrdinal: 20),
    combatTurn: SuroyPveTurnState(
      round: 14,
      usageByBeingId: SuroyPveTurnState.begin(
        party.activeBeings.map((being) => being.runtimeId),
      ).usageByBeingId,
    ),
    pveStatus: const SuroyPveStatusState(),
    book1BossSkill: const SuroyBook1BossSkillState(),
    aswangSkill: const SuroyAswangSkillState(),
    tikbalangSkill: const SuroyTikbalangSkillState(),
    kapreSkill: const SuroyKapreSkillState(),
    playerManananggalSkill: const SuroyManananggalSkillState(),
    sirenaSkill: const SuroySirenaSkillState(),
    duwendeSkill: const SuroyDuwendeSkillState(),
    endgameActionsRemaining: 3,
    consumedOneShotIds: const <String>{},
  );
}

SuroyBook1KapreDefeatCinematic completedKapreScene() {
  final factory = const SuroyBook1KapreDefeatCinematicFactory();
  var scene = factory.prepare(
    campaign: sourceCampaign(),
    party: reachedParty(),
    reached: reachedRuntime(),
  );
  scene = SuroyBook1KapreDefeatCinematic(
    campaign: const SuroyKapreDefeatProgress(
      stage: SuroyKapreDefeatProgress.ambushArmedStage,
    ).stamp(scene.campaign),
    party: scene.party,
    runtime: scene.runtime,
  );
  return factory.complete(
    campaign: scene.campaign,
    party: scene.party,
    reached: scene.runtime,
  );
}

SuroyBook1TrioLastStand enteredLastStand() {
  final completed = completedKapreScene();
  return _factory.prepare(
    campaign: completed.campaign,
    party: completed.party,
    reached: completed.runtime,
    seed: 62,
  );
}

Future<void> tick(WidgetTester tester, [int frames = 45]) async {
  for (var frame = 0; frame < frames; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  test('K62 progress is singular, sequential and capped at three responses', () {
    var campaign = sourceCampaign();
    for (var response = 0;
        response <= SuroyTrioLastStandProgress.requiredResponses;
        response++) {
      campaign = SuroyTrioLastStandProgress(
        responsesCompleted: response,
      ).stamp(campaign);
      expect(
        SuroyTrioLastStandProgress.read(campaign).responsesCompleted,
        response,
      );
      expect(
        campaign.storyFlags.where(
          (flag) => flag.startsWith(SuroyTrioLastStandProgress.prefix),
        ),
        hasLength(1),
      );
    }
    final corrupt = campaign.copyWith(storyFlags: <String>{
      ...campaign.storyFlags,
      '${SuroyTrioLastStandProgress.cursorPrefix}1',
    });
    expect(
      () => SuroyTrioLastStandProgress.read(corrupt),
      throwsFormatException,
    );
  });

  test('K62 entry keeps the reached trio owners and spawns pressure one', () {
    final completed = completedKapreScene();
    final lastStand = _factory.prepare(
      campaign: completed.campaign,
      party: completed.party,
      reached: completed.runtime,
      seed: 62,
    );
    final kapre = lastStand.party.beings.values.singleWhere(
      (being) => being.kind == SuroyPlayerBeingKind.kapre,
    );

    expect(lastStand.campaign.activeCheckpointId,
        'ch18.siquijor.trio_last_stand');
    expect(lastStand.campaign.currentChapterId, 'chapter_18');
    expect(lastStand.runtime.canonicalPhaseId, _phase.name);
    expect(lastStand.runtime.objective, isNull);
    expect(lastStand.runtime.combatTurn, same(completed.runtime.combatTurn));
    expect(lastStand.runtime.aswangSkill, same(completed.runtime.aswangSkill));
    expect(lastStand.runtime.tikbalangSkill,
        same(completed.runtime.tikbalangSkill));
    expect(lastStand.runtime.duwendeSkill,
        same(completed.runtime.duwendeSkill));
    expect(lastStand.runtime.endgameActionsRemaining, 3);
    expect(kapre.isActive, isFalse);
    expect(lastStand.party.activeBeings, hasLength(3));
    expect(lastStand.runtime.pveRuntime!.activeEnemies, hasLength(2));
    expect(
      lastStand.runtime.pressure!.emittedWaveIds,
      contains('book1.endgame.siquijor.trio_last_stand.response.1'),
    );
    expect(
      _factory.acceptsResume(
        lastStand.runtime,
        traySignature: 'trio.last.stand.tray',
      ),
      isTrue,
    );
  });

  test('K62 reaches scripted endpoint after three hostile responses', () {
    var lastStand = enteredLastStand();
    for (var response = 1;
        response <= SuroyTrioLastStandProgress.requiredResponses;
        response++) {
      lastStand = _factory.completeResponse(
        campaign: lastStand.campaign,
        party: lastStand.party,
        reached: lastStand.runtime,
        seed: 62,
      );
      expect(
        SuroyTrioLastStandProgress.read(lastStand.campaign)
            .responsesCompleted,
        response,
      );
    }

    expect(
      _factory.isComplete(
        campaign: lastStand.campaign,
        party: lastStand.party,
        runtime: lastStand.runtime,
      ),
      isTrue,
    );
    expect(lastStand.campaign.activeCheckpointId,
        'ch18.siquijor.trio_last_stand');
    expect(lastStand.runtime.pveRuntime!.waves.keys.where(
      (id) => id.startsWith('book1.endgame.siquijor.trio_last_stand.'),
    ), hasLength(3));
  });

  test('K62 all-trio overwhelm completes Story progression, not Game Over', () {
    final entered = enteredLastStand();
    var overwhelmedParty = entered.party;
    for (final being in entered.party.activeBeings.toList()) {
      overwhelmedParty = const SuroyPlayerPartyRuntime().applyDamage(
        state: overwhelmedParty,
        runtimeId: being.runtimeId,
        damage: being.hp,
      );
    }
    final completed = _factory.completeResponse(
      campaign: entered.campaign,
      party: overwhelmedParty,
      reached: entered.runtime,
      seed: 62,
    );

    expect(overwhelmedParty.activeBeings, isEmpty);
    expect(SuroyTrioLastStandProgress.read(completed.campaign).complete, isTrue);
    expect(completed.campaign.activeCheckpointId,
        'ch18.siquijor.trio_last_stand');
  });

  test('K62 persists destination before checkpoint and reloads it', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final completed = completedKapreScene();
    await const SuroyPersistenceRepository().saveCampaign(completed.campaign);
    final entered = _factory.prepare(
      campaign: completed.campaign,
      party: completed.party,
      reached: completed.runtime,
      seed: 62,
    );
    const service = SuroyBook1TrioLastStandService();
    await service.commitEntry(entered);

    final campaign =
        (await const SuroyPersistenceRepository().loadCampaign()).value!;
    expect(campaign.activeCheckpointId, 'ch18.siquijor.trio_last_stand');
    final restored = await service.load(
      traySignature: 'trio.last.stand.tray',
    );
    expect(restored, isNotNull);
    expect(restored!.combatTurn!.round, 14);
    expect(restored.pveRuntime!.activeEnemies, hasLength(2));
    expect(
      await service.load(
        traySignature: 'trio.last.stand.tray',
        isEphemeralQa: true,
      ),
      isNull,
    );
  });

  testWidgets('K62 canonical QA mounts a playable three-Being Court',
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
        mapId: SuroyBook1MapIds.siquijor,
        storyFacing: true,
        qaPreset: SuroyEndgameQaPreset.canonicalPhase,
        qaCanonicalPhase: _phase,
      ),
    ));
    await tick(tester);

    final court = tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
    expect(
      court.beings.where((being) => being.ownerId == 'player_a'),
      hasLength(3),
    );
    expect(
      court.beings.any((being) => being.beingId == 'kapre' &&
          being.ownerId == 'player_a'),
      isFalse,
    );
    expect(
      find.text('TRIO LAST STAND · 0/3 RESPONSES · HOLD TOGETHER'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('k1061_kapre_letterbox_top')), findsNothing);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getKeys(), <String>{'sentinel'});
    expect(preferences.getString('sentinel'), 'keep');
  });

  test('K62 defers Coin Shine, Bakunawa reveal and Tribute', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final milestone = screen.substring(
      screen.indexOf('// M77.36K.10.62:'),
      screen.indexOf('// M77.36K.10.62 END:'),
    );
    final profile = File(
      'lib/features/suroy/objectives/domain/'
      'suroy_book1_trio_last_stand_profile.dart',
    ).readAsStringSync();

    expect(milestone, isNot(contains('ch18CoinShineFogClearCinematic')));
    expect(milestone, isNot(contains('ch18SiquijorBakunawaReveal')));
    expect(milestone, isNot(contains('TributeTransaction')));
    expect(profile, isNot(contains('SuroyGabaBeingKind.manananggal')));
    expect(screen, isNot(contains('SuroyGabaBeingKind.manananggal')));
  });

  test('K62 keeps Chapter 18 outside frozen K10.9.1 and K10.10.1 blocks', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    String frozenBlock(String startMarker, String endMarker) {
      final start = screen.indexOf(startMarker);
      final end = screen.indexOf(endMarker, start + 1);
      expect(start, isNonNegative);
      expect(end, greaterThan(start));
      return screen.substring(start, end);
    }

    expect(
      frozenBlock(
        '// M77.36K.10.9.1: canonical Davao runtime capture bridge.',
        '// M77.36K.10.9.1 END: capture-only; no save trigger.',
      ),
      isNot(contains('ch18')),
    );
    expect(
      frozenBlock(
        '// M77.36K.10.10.1: Davao identity-checked load and atomic apply.',
        '// M77.36K.10.10.1 END: helpers only; no live restore call site.',
      ),
      isNot(contains('ch18')),
    );
    final qaBlock = frozenBlock(
      '// M77.36K.10.12: canonical QA fresh runtime atomic-apply convergence.',
      '// M77.36K.10.12 END: fresh QA only; no storage load or save.',
    );
    expect(
      qaBlock,
      contains('_supportsCanonicalDavaoRuntimePhase(phase)'),
    );
    expect(qaBlock, isNot(contains('ch18')));
    for (final markers in <(String, String)>[
      (
        '// M77.36K.10.14: identity-gated normal Story Davao save helper.',
        '// M77.36K.10.14 END: helper only; committed call sites remain deferred.',
      ),
      (
        '// M77.36K.10.16: shared canonical Davao save eligibility.',
        '// M77.36K.10.16 END: shared save eligibility.',
      ),
    ]) {
      expect(
        frozenBlock(markers.$1, markers.$2),
        contains('_supportsCanonicalDavaoRuntimePhase(phase)'),
      );
    }
    expect(screen, contains('_supportsTrioLastStandRuntimePhase'));
  });
}
