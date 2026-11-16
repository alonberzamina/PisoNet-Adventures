import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_book1_coin_shine_fog_clear_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_coin_shine_fog_clear.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_kapre_defeat_cinematic.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_trio_last_stand.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_kapre_defeat_progress.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_trio_last_stand_progress.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_nanai_alitaptap_battlefield_reveal.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_turn_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_state.dart';

const _factory = SuroyBook1CoinShineFogClearFactory();

SuroyPlayerPartyState _openingParty() =>
    const SuroyBook1EndgameAuthoredParty().ensureSiquijorOpening(
      const SuroyPlayerPartyState(),
    );

SuroyBook1EndgameDecodedRuntimeState _postSirenaRuntime() {
  final party = _openingParty();
  return SuroyBook1EndgameDecodedRuntimeState(
    canonicalPhaseId:
        SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated.name,
    mapId: SuroyBook1MapIds.siquijor,
    traySignature: 'coin.shine.tray',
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

SuroyCampaignState _postSirenaCampaign() =>
    const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
      campaign: const SuroyCampaignState(
        campaignId: 'suroy_story',
        currentChapterId: 'chapter_17',
        currentStoryNodeId: 'book1_endgame_siquijor_hold',
      ),
      phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated,
    );

SuroyBook1TrioLastStand _completedLastStand() {
  const kapreFactory = SuroyBook1KapreDefeatCinematicFactory();
  var kapre = kapreFactory.prepare(
    campaign: _postSirenaCampaign(),
    party: _openingParty(),
    reached: _postSirenaRuntime(),
  );
  kapre = SuroyBook1KapreDefeatCinematic(
    campaign: const SuroyKapreDefeatProgress(
      stage: SuroyKapreDefeatProgress.ambushArmedStage,
    ).stamp(kapre.campaign),
    party: kapre.party,
    runtime: kapre.runtime,
  );
  final completedKapre = kapreFactory.complete(
    campaign: kapre.campaign,
    party: kapre.party,
    reached: kapre.runtime,
  );
  const trioFactory = SuroyBook1TrioLastStandFactory();
  var trio = trioFactory.prepare(
    campaign: completedKapre.campaign,
    party: completedKapre.party,
    reached: completedKapre.runtime,
    seed: 63,
  );
  for (var response = 0;
      response < SuroyTrioLastStandProgress.requiredResponses;
      response++) {
    trio = trioFactory.completeResponse(
      campaign: trio.campaign,
      party: trio.party,
      reached: trio.runtime,
      seed: 63,
    );
  }
  return trio;
}

void main() {
  test('K63 arms Coin Shine without changing reached gameplay owners', () {
    final reached = _completedLastStand();
    const exploration = SuroyBook1ExplorationState(
      maps: <String, SuroyMapExplorationState>{
        SuroyBook1MapIds.siquijor: SuroyMapExplorationState(
          mapId: SuroyBook1MapIds.siquijor,
          discoveredHexes: <int>{0, 1, 2},
          currentHex: 12,
        ),
      },
    );
    final scene = _factory.prepare(
      campaign: reached.campaign,
      party: reached.party,
      reached: reached.runtime,
      exploration: exploration,
    );

    expect(scene.campaign.activeCheckpointId,
        'ch18.cinematic.coin_shine_fog_clear');
    expect(scene.runtime.canonicalPhaseId,
        SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic.name);
    expect(scene.party, same(reached.party));
    expect(scene.runtime.pveRuntime, same(reached.runtime.pveRuntime));
    expect(scene.runtime.combatTurn, same(reached.runtime.combatTurn));
    expect(scene.runtime.aswangSkill, same(reached.runtime.aswangSkill));
    expect(scene.runtime.tikbalangSkill, same(reached.runtime.tikbalangSkill));
    expect(scene.runtime.duwendeSkill, same(reached.runtime.duwendeSkill));
    expect(scene.runtime.endgameActionsRemaining, 3);
    expect(scene.exploration, same(exploration));
    expect(scene.runtime.consumedOneShotIds,
        isNot(contains(SuroyBook1CoinShineFogClearFactory.oneShotId)));
  });

  test('K63 completion consumes once and discovers all 30 Court hexes', () {
    final reached = _completedLastStand();
    const exploration = SuroyBook1ExplorationState();
    final armed = _factory.prepare(
      campaign: reached.campaign,
      party: reached.party,
      reached: reached.runtime,
      exploration: exploration,
    );
    final completed = _factory.complete(
      campaign: armed.campaign,
      party: armed.party,
      reached: armed.runtime,
      exploration: armed.exploration,
    );

    expect(completed.exploration.forMap(SuroyBook1MapIds.siquijor)
        .discoveredHexes, hasLength(30));
    expect(completed.runtime.consumedOneShotIds,
        contains(SuroyBook1CoinShineFogClearFactory.oneShotId));
    expect(completed.runtime.pveRuntime, same(armed.runtime.pveRuntime));
    expect(completed.party, same(armed.party));
    expect(_factory.isComplete(
      campaign: completed.campaign,
      party: completed.party,
      runtime: completed.runtime,
      exploration: completed.exploration,
    ), isTrue);
    expect(() => _factory.complete(
      campaign: completed.campaign,
      party: completed.party,
      reached: completed.runtime,
      exploration: completed.exploration,
    ), throwsStateError);
  });

  test('K63 persists armed destination then completed runtime and fog',
      () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final reached = _completedLastStand();
    await const SuroyPersistenceRepository().saveCampaign(reached.campaign);
    final armed = _factory.prepare(
      campaign: reached.campaign,
      party: reached.party,
      reached: reached.runtime,
      exploration: const SuroyBook1ExplorationState(),
    );
    const service = SuroyBook1CoinShineFogClearService();
    await service.commitEntry(armed);
    expect((await const SuroyPersistenceRepository().loadCampaign()).value!
        .activeCheckpointId, 'ch18.cinematic.coin_shine_fog_clear');
    expect(await service.load(traySignature: 'coin.shine.tray'), isNotNull);

    final completed = _factory.complete(
      campaign: armed.campaign,
      party: armed.party,
      reached: armed.runtime,
      exploration: armed.exploration,
    );
    await service.commitCompletion(
      completed,
      previousParty: armed.party,
      previousRuntime: armed.runtime,
      previousExploration: armed.exploration,
    );
    final restored = await service.load(traySignature: 'coin.shine.tray');
    expect(restored!.consumedOneShotIds,
        contains(SuroyBook1CoinShineFogClearFactory.oneShotId));
  });

  testWidgets('K63 canonical QA migrates into the K68 Court-only reveal',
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
        qaCanonicalPhase:
            SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic,
      ),
    ));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.byKey(const Key('k1068_alitaptap_letterbox_top')), findsOneWidget);
    expect(find.byKey(const Key('k1068_alitaptap_letterbox_bottom')), findsOneWidget);
    expect(find.byType(SuroyAlitaptapFogRevealOverlay), findsOneWidget);
    expect(find.byType(SuroyNanaiAlitaptapCourtOverlay), findsOneWidget);

    await tester.pump(const Duration(seconds: 6));
    await tester.pump();
    expect(find.byKey(const Key('k1068_alitaptap_letterbox_top')), findsNothing);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getKeys(), <String>{'sentinel'});
  });

  test('K63 remains a readable legacy save but has no live Coin mount', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final milestone = screen.substring(
      screen.indexOf('// M77.36K.10.68:'),
      screen.indexOf('// M77.36K.10.68 END:'),
    );
    expect(milestone, contains('ch18SiquijorBakunawaReveal'));
    expect(screen, isNot(contains('SuroyCoinShineCourtOverlay(')));
    expect(screen, contains('SuroyNanaiAlitaptapCourtOverlay('));
    expect(screen, isNot(contains('SuroyGabaBeingKind.manananggal')));
  });
}
