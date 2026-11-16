import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_kapre_defeat_cinematic_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_kapre_defeat_cinematic.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_kapre_defeat_progress.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_kapre_defeat_court_cinematic.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_repository.dart';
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

const _factory = SuroyBook1KapreDefeatCinematicFactory();
const _phase = SuroyBook1EndgamePhase.ch17KapreDefeatCinematic;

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
    traySignature: 'kapre.scene.tray',
    objective: null,
    pressure: const SuroyObjectivePressureState(
      emittedWaveIds: <String>{'siquijor.wave.1', 'siquijor.wave.2'},
    ),
    pveRuntime: const SuroyPveRuntimeState(
      completedWaveIds: <String>{'siquijor.wave.1', 'siquijor.wave.2'},
      nextRuntimeOrdinal: 17,
    ),
    combatTurn: SuroyPveTurnState(
      round: 12,
      usageByBeingId: SuroyPveTurnState.begin(
        party.activeBeings.map((being) => being.runtimeId),
      ).usageByBeingId,
    ),
    pveStatus: const SuroyPveStatusState(),
    book1BossSkill: const SuroyBook1BossSkillState(),
    aswangSkill: const SuroyAswangSkillState(),
    tikbalangSkill: const SuroyTikbalangSkillState(
      ikotIkotLastUsedRoundByBeing: <String, int>{'player_tikbalang_3': 10},
    ),
    kapreSkill: const SuroyKapreSkillState(),
    playerManananggalSkill: const SuroyManananggalSkillState(),
    sirenaSkill: const SuroySirenaSkillState(),
    duwendeSkill: const SuroyDuwendeSkillState(),
    endgameActionsRemaining: 2,
    consumedOneShotIds: const <String>{
      'ch16.teleport.biringan_to_siquijor',
    },
  );
}

Future<void> tick(WidgetTester tester, [int frames = 45]) async {
  for (var frame = 0; frame < frames; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  test('K61 progress is singular, sequential and resumable', () {
    var campaign = sourceCampaign();
    for (var stage = 0;
        stage <= SuroyKapreDefeatProgress.completeStage;
        stage++) {
      final progress = SuroyKapreDefeatProgress(stage: stage);
      campaign = progress.stamp(campaign);
      expect(SuroyKapreDefeatProgress.read(campaign).stage, stage);
      expect(
        campaign.storyFlags
            .where((flag) => flag.startsWith(SuroyKapreDefeatProgress.prefix)),
        hasLength(1),
      );
    }
    final corrupt = campaign.copyWith(storyFlags: <String>{
      ...campaign.storyFlags,
      '${SuroyKapreDefeatProgress.cursorPrefix}1',
    });
    expect(() => SuroyKapreDefeatProgress.read(corrupt), throwsFormatException);
  });

  test('K61 entry preserves reached owners, party, positions and turn', () {
    final reached = reachedRuntime();
    final party = reachedParty();
    final scene = _factory.prepare(
      campaign: sourceCampaign(),
      party: party,
      reached: reached,
    );

    expect(scene.party, same(party));
    expect(scene.campaign.activeCheckpointId, 'ch17.cinematic.kapre_defeat');
    expect(scene.campaign.storyFlags, contains('keep.flag'));
    expect(scene.runtime.canonicalPhaseId, _phase.name);
    expect(scene.runtime.objective, isNull);
    expect(scene.runtime.pressure, same(reached.pressure));
    expect(scene.runtime.pveRuntime, same(reached.pveRuntime));
    expect(scene.runtime.combatTurn, same(reached.combatTurn));
    expect(scene.runtime.aswangSkill, same(reached.aswangSkill));
    expect(scene.runtime.tikbalangSkill, same(reached.tikbalangSkill));
    expect(scene.runtime.kapreSkill, same(reached.kapreSkill));
    expect(scene.runtime.playerManananggalSkill,
        same(reached.playerManananggalSkill));
    expect(scene.runtime.sirenaSkill, same(reached.sirenaSkill));
    expect(scene.runtime.duwendeSkill, same(reached.duwendeSkill));
    expect(scene.runtime.endgameActionsRemaining, 2);
    expect(scene.runtime.consumedOneShotIds,
        isNot(contains(SuroyBook1KapreDefeatCinematicFactory.oneShotId)));
    expect(_factory.acceptsResume(
      scene.runtime,
      traySignature: 'kapre.scene.tray',
    ), isTrue);
  });

  test('K61 armed ambush defeats only Kapre and consumes the one-shot once', () {
    var scene = _factory.prepare(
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
    final completed = _factory.complete(
      campaign: scene.campaign,
      party: scene.party,
      reached: scene.runtime,
    );
    final kapre = completed.party.beings.values.singleWhere(
      (being) => being.kind == SuroyPlayerBeingKind.kapre,
    );

    expect(kapre.hp, 0);
    expect(kapre.status, SuroyPlayerBeingStatus.defeated);
    expect(
      completed.party.activeBeings.map((being) => being.kind).toSet(),
      <SuroyPlayerBeingKind>{
        SuroyPlayerBeingKind.aswang,
        SuroyPlayerBeingKind.tikbalang,
        SuroyPlayerBeingKind.duwende,
      },
    );
    expect(completed.party.nextOrdinal, scene.party.nextOrdinal);
    expect(completed.runtime.combatTurn, same(scene.runtime.combatTurn));
    expect(completed.runtime.tikbalangSkill,
        same(scene.runtime.tikbalangSkill));
    expect(completed.runtime.endgameActionsRemaining, 2);
    expect(completed.runtime.consumedOneShotIds,
        contains(SuroyBook1KapreDefeatCinematicFactory.oneShotId));
    expect(_factory.isComplete(
      campaign: completed.campaign,
      party: completed.party,
      runtime: completed.runtime,
    ), isTrue);
    expect(() => _factory.complete(
      campaign: completed.campaign,
      party: completed.party,
      reached: completed.runtime,
    ), throwsStateError);
  });

  test('K61 commits destination before checkpoint and reloads it', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await const SuroyPersistenceRepository().saveCampaign(sourceCampaign());
    final scene = _factory.prepare(
      campaign: sourceCampaign(),
      party: reachedParty(),
      reached: reachedRuntime(),
    );
    const service = SuroyBook1KapreDefeatCinematicService();
    await service.commitEntry(scene);

    expect(
      (await const SuroyPersistenceRepository().loadCampaign())
          .value!
          .activeCheckpointId,
      'ch17.cinematic.kapre_defeat',
    );
    final restored = await service.load(traySignature: 'kapre.scene.tray');
    expect(restored, isNotNull);
    expect(restored!.combatTurn!.round, 12);
    expect(restored.endgameActionsRemaining, 2);
    expect(await service.load(
      traySignature: 'kapre.scene.tray',
      isEphemeralQa: true,
    ), isNull);

    var campaign = scene.campaign;
    for (var stage = 1;
        stage <= SuroyKapreDefeatProgress.ambushArmedStage;
        stage++) {
      campaign = SuroyKapreDefeatProgress(stage: stage).stamp(campaign);
      await service.saveProgress(campaign);
    }
    final completed = _factory.complete(
      campaign: campaign,
      party: scene.party,
      reached: scene.runtime,
    );
    await service.commitCompletion(
      completed,
      previousParty: scene.party,
      previousRuntime: scene.runtime,
    );
    final completedRuntime =
        await service.load(traySignature: 'kapre.scene.tray');
    expect(completedRuntime!.consumedOneShotIds,
        contains(SuroyBook1KapreDefeatCinematicFactory.oneShotId));
    final completedParty = await const SuroyPlayerPartyRepository()
        .loadForMap(SuroyBook1MapIds.siquijor);
    expect(completedParty!.party.activeBeings, hasLength(3));
  });

  testWidgets('K61 QA uses the clean live Court and writes no storage',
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

    expect(find.byType(SuroyKapreDefeatCourtCinematic), findsOneWidget);
    expect(find.byKey(const Key('k1061_kapre_letterbox_top')), findsOneWidget);
    expect(
      find.byKey(const Key('k1061_kapre_letterbox_bottom')),
      findsOneWidget,
    );
    final hud = tester.widget<SuroyPixelCombatHud>(
      find.byType(SuroyPixelCombatHud),
    );
    expect(hud.hideChrome, isTrue);
    expect(hud.onPass, isNull);
    final court = tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
    expect(court.controls.showHexBorders, isFalse);
    expect(court.controls.showHexNumbers, isFalse);
    expect(
      court.beings.any((being) => being.beingId == 'kapre'),
      isTrue,
    );

    for (var line = 0; line < SuroyKapreDefeatProgress.lineCount; line++) {
      await tester.tap(find.byKey(const Key('k1061_kapre_defeat_continue')));
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 900));
    expect(
      find.byKey(const Key('k10611_kapre_gaba_aura_gathering')),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 1900));
    expect(find.byKey(const Key('k10611_kapre_waterblast')), findsOneWidget);
    final impactPendingCourt =
        tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
    expect(
      impactPendingCourt.beings.any((being) => being.beingId == 'kapre'),
      isTrue,
    );
    await tester.pump(const Duration(milliseconds: 2900));
    expect(
      find.byKey(const Key('k10611_boy_kapre_aftermath')),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump();
    expect(find.byType(SuroyKapreDefeatCourtCinematic), findsNothing);
    final completedCourt =
        tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
    expect(
      completedCourt.beings.any((being) => being.beingId == 'kapre'),
      isFalse,
    );

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getKeys(), <String>{'sentinel'});
    expect(preferences.getString('sentinel'), 'keep');
  });

  test('K61 wiring is Court-only and Chapter 18 remains deferred', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final presentation = File(
      'lib/features/suroy/presentation/suroy_kapre_defeat_court_cinematic.dart',
    ).readAsStringSync();
    expect(screen, contains('SuroyKapreDefeatCourtDialogueOverlay('));
    expect(screen, contains('hideChrome:'));
    expect(presentation, contains('SuroyPixelCourtOverlayGeometry'));
    expect(presentation, contains('_KapreGabaWaterBlastPainter'));
    expect(presentation, contains('k10611_kapre_gaba_aura_gathering'));
    expect(presentation, isNot(contains('k1061_kapre_gaba_assault')));
    expect(presentation, isNot(contains('Image.asset(')));
    expect(presentation, isNot(contains('Navigator.')));
    final milestone = screen.substring(
      screen.indexOf('// M77.36K.10.61:'),
      screen.indexOf('// M77.36K.10.61 END:'),
    );
    expect(milestone, isNot(contains('ch18SiquijorTrioLastStand')));
    expect(screen, isNot(contains('SuroyGabaBeingKind.manananggal')));
  });
}
