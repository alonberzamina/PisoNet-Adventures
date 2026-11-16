import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_book1_alitaptap_battlefield_reveal_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_alitaptap_battlefield_reveal.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_bakunawa_final_battle_runtime.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_climax_milestone_contract.dart';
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
import 'package:pisonet_adventures/features/suroy/presentation/suroy_gaba_bakunawa_court_art.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_nanai_alitaptap_battlefield_reveal.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_nanai_tutorial_alitaptap_guide.dart';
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

const _factory = SuroyBook1AlitaptapBattlefieldRevealFactory();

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
    traySignature: 'alitaptap.reveal.tray',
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
    seed: 68,
  );
  for (var response = 0;
      response < SuroyTrioLastStandProgress.requiredResponses;
      response++) {
    trio = trioFactory.completeResponse(
      campaign: trio.campaign,
      party: trio.party,
      reached: trio.runtime,
      seed: 68,
    );
  }
  return trio;
}

void main() {
  test('K68 arms Nanai reveal from the completed Last Stand', () {
    final reached = _completedLastStand();
    const exploration = SuroyBook1ExplorationState();
    final reveal = _factory.prepare(
      campaign: reached.campaign,
      party: reached.party,
      reached: reached.runtime,
      exploration: exploration,
    );

    expect(reveal.campaign.activeCheckpointId,
        'ch18.siquijor.bakunawa_reveal');
    expect(reveal.runtime.canonicalPhaseId,
        SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal.name);
    expect(reveal.party, same(reached.party));
    expect(reveal.runtime.pveRuntime, same(reached.runtime.pveRuntime));
    expect(reveal.runtime.combatTurn, same(reached.runtime.combatTurn));
    expect(reveal.runtime.endgameActionsRemaining, 3);
    expect(reveal.exploration, same(exploration));
    expect(reveal.runtime.consumedOneShotIds,
        isNot(contains(SuroyBook1AlitaptapBattlefieldRevealFactory.oneShotId)));
  });

  test('K68 projects armed and completed K63 saves through one reveal', () {
    final reached = _completedLastStand();
    final legacyArmed = const SuroyBook1CoinShineFogClearFactory().prepare(
      campaign: reached.campaign,
      party: reached.party,
      reached: reached.runtime,
      exploration: const SuroyBook1ExplorationState(),
    );
    final migratedArmed = _factory.prepare(
      campaign: legacyArmed.campaign,
      party: legacyArmed.party,
      reached: legacyArmed.runtime,
      exploration: legacyArmed.exploration,
    );
    expect(migratedArmed.runtime.consumedOneShotIds,
        isNot(contains(SuroyBook1AlitaptapBattlefieldRevealFactory.oneShotId)));

    final legacyCompleted = const SuroyBook1CoinShineFogClearFactory().complete(
      campaign: legacyArmed.campaign,
      party: legacyArmed.party,
      reached: legacyArmed.runtime,
      exploration: legacyArmed.exploration,
    );
    final migratedCompleted = _factory.prepare(
      campaign: legacyCompleted.campaign,
      party: legacyCompleted.party,
      reached: legacyCompleted.runtime,
      exploration: legacyCompleted.exploration,
    );
    expect(migratedCompleted.runtime.consumedOneShotIds,
        contains(SuroyBook1CoinShineFogClearFactory.oneShotId));
    expect(migratedCompleted.runtime.consumedOneShotIds,
        isNot(contains(SuroyBook1AlitaptapBattlefieldRevealFactory.oneShotId)));
  });

  test('K68 completion reveals all 30 hexes and consumes exactly once', () {
    final reached = _completedLastStand();
    final armed = _factory.prepare(
      campaign: reached.campaign,
      party: reached.party,
      reached: reached.runtime,
      exploration: const SuroyBook1ExplorationState(),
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
        contains(SuroyBook1AlitaptapBattlefieldRevealFactory.oneShotId));
    expect(completed.runtime.pveRuntime, same(armed.runtime.pveRuntime));
    expect(
      completed.runtime.pveRuntime!.enemies.keys,
      armed.runtime.pveRuntime!.enemies.keys,
    );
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

  test('K68 persists armed destination then completed fog and one-shot',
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
    const service = SuroyBook1AlitaptapBattlefieldRevealService();
    await service.commitEntry(armed);
    expect((await const SuroyPersistenceRepository().loadCampaign()).value!
        .activeCheckpointId, 'ch18.siquijor.bakunawa_reveal');
    expect(await service.load(traySignature: 'alitaptap.reveal.tray'),
        isNotNull);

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
    final restored =
        await service.load(traySignature: 'alitaptap.reveal.tray');
    expect(restored!.consumedOneShotIds,
        contains(SuroyBook1AlitaptapBattlefieldRevealFactory.oneShotId));
  });

  testWidgets('K68 canonical QA reveals Alitaptap, army and Bakunawa',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues(<String, Object>{'sentinel': 'keep'});

    await tester.pumpWidget(const MaterialApp(
      home: SuroyAdventureHexMapScreen(
        mapId: SuroyBook1MapIds.siquijor,
        storyFacing: true,
        qaPreset: SuroyEndgameQaPreset.canonicalPhase,
        qaCanonicalPhase:
            SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
      ),
    ));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.byKey(const Key('k1068_alitaptap_letterbox_top')), findsOneWidget);
    expect(find.byKey(const Key('k1068_alitaptap_letterbox_bottom')), findsOneWidget);
    expect(find.byType(SuroyAlitaptapFogRevealOverlay), findsOneWidget);
    expect(find.byType(SuroyNanaiAlitaptapCourtOverlay), findsOneWidget);
    expect(find.byType(SuroyNanaiTutorialAlitaptapGuide), findsOneWidget);
    expect(
      find.byKey(const Key('k1068_tutorial_alitaptap_reveal_front')),
      findsOneWidget,
    );
    expect(find.byType(SuroyGabaBakunawaCourtArt), findsNothing);

    await tester.pump(const Duration(seconds: 4));
    expect(find.byKey(const Key('k1068_gaba_bakunawa_staging')), findsOneWidget);
    expect(find.byType(SuroyGabaBakunawaCourtArt), findsOneWidget);
    expect(find.byKey(const Key('k1066_bakunawa_gaba_aura')), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.byKey(const Key('k1068_alitaptap_letterbox_top')), findsNothing);
    expect(find.byType(SuroyGabaBakunawaCourtArt), findsOneWidget);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getKeys(), <String>{'sentinel'});
  });

  test('K68 keeps revealed forces presentation-only and advances the plan', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final domain = File(
      'lib/features/suroy/domain/'
      'suroy_book1_alitaptap_battlefield_reveal.dart',
    ).readAsStringSync();

    expect(SuroyBook1AlitaptapBattlefieldRevealFactory.revealedGabaHexes,
        hasLength(7));
    expect(domain, isNot(contains('SuroyGabaBeingKind.bakunawa')));
    expect(domain, isNot(contains('SuroyGabaBeingKind.manananggal')));
    expect(screen, isNot(contains('SuroyCoinShineCourtOverlay(')));
    expect(screen, contains('SuroyBakunawaFinalBattleRuntime.revealedArmy'));
    expect(SuroyBakunawaFinalBattleRuntime.revealedArmy, hasLength(7));
    expect(SuroyBakunawaFinalBattleRuntime.revealedArmy.last.id,
        'k1068:gaba:7');
    expect(SuroyBook1ClimaxLockedContract.lastValidatedBaseline,
        'M77.36K.10.68.2');
    expect(SuroyBook1ClimaxLockedContract.implementedThrough,
        'M77.36K.10.71');
    expect(SuroyBook1ClimaxLockedContract.nextMilestone, 'M77.36K.10.72');
  });
}
