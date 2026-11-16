import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_book1_tribute_commit_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_kaptan_climax_handoff_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_climax_story_result_service.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_climax_story_result.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_bakunawa_final_battle.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_repository.dart';
import 'package:pisonet_adventures/features/suroy/tray/data/suroy_tray_repository.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_alitaptap_battlefield_reveal.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_balete_coin_discovery.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_revealed_court_refusal.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_kaptan_coin_tutorial_progress.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_revealed_court_refusal_progress.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';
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
import 'package:pisonet_adventures/features/suroy/tray/domain/suroy_tray_snapshot.dart';

const _tray = SuroyTraySnapshot(coinQuantities: <String, int>{
  'being:aswang': 1,
  'being:tikbalang': 1,
  'being:duwende': 1,
  SuroyKaptanCoinTutorialProgress.coinKey: 1,
});

SuroyCampaignState _campaign({bool armed = true}) {
  final phase = const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
    campaign: const SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: 'chapter_18',
      currentStoryNodeId: 'book1_endgame_siquijor_hold',
    ),
    phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
  );
  return SuroyKaptanCoinTutorialProgress(armed ? 4 : 3).stamp(
    const SuroyRevealedCourtRefusalProgress(line: 10).stamp(phase),
  );
}

SuroyPlayerPartyState _party() {
  final opening = const SuroyBook1EndgameAuthoredParty()
      .ensureSiquijorOpening(const SuroyPlayerPartyState());
  return SuroyPlayerPartyState(
    beings: <String, SuroyPlayerBeing>{
      for (final being in opening.beings.values)
        being.runtimeId: being.kind == SuroyPlayerBeingKind.kapre
            ? being.copyWith(hp: 0, status: SuroyPlayerBeingStatus.defeated)
            : being,
    },
    nextOrdinal: opening.nextOrdinal,
  );
}

SuroyBook1EndgameDecodedRuntimeState _runtime({String? signature}) =>
    SuroyBook1EndgameDecodedRuntimeState(
      canonicalPhaseId:
          SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal.name,
      mapId: 'siquijor',
      traySignature: signature ?? _tray.signature,
      objective: null,
      pressure: const SuroyObjectivePressureState(),
      pveRuntime: const SuroyPveRuntimeState(),
      combatTurn: SuroyPveTurnState.begin(
        _party().activeBeings.map((being) => being.runtimeId),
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
      consumedOneShotIds: const <String>{
        SuroyBook1AlitaptapBattlefieldRevealFactory.oneShotId,
        SuroyBook1BaleteCoinDiscoveryFactory.oneShotId,
        SuroyBook1RevealedCourtRefusalFactory.oneShotId,
      },
    );

Future<void> _seedReachedCourt() async {
  final source = _runtime();
  await const SuroyPersistenceRepository().saveCampaign(_campaign());
  expect((await const SuroyTrayRepository().saveAtCheckpoint(
    snapshot: _tray, campaign: _campaign(),
  )).saved, isTrue);
  expect(await const SuroyPlayerPartyRepository().saveForMap(
    mapId: 'siquijor', traySignature: _tray.signature, party: _party(),
  ), isTrue);
  expect(await const SuroyBook1EndgameRuntimeStateRepository().saveRuntime(
    canonicalPhaseId: source.canonicalPhaseId,
    mapId: source.mapId,
    traySignature: source.traySignature,
    objective: source.objective,
    pressure: source.pressure,
    pveRuntime: source.pveRuntime,
    combatTurn: source.combatTurn,
    pveStatus: source.pveStatus,
    book1BossSkill: source.book1BossSkill,
    aswangSkill: source.aswangSkill,
    tikbalangSkill: source.tikbalangSkill,
    kapreSkill: source.kapreSkill,
    playerManananggalSkill: source.playerManananggalSkill,
    sirenaSkill: source.sirenaSkill,
    duwendeSkill: source.duwendeSkill,
    endgameActionsRemaining: source.endgameActionsRemaining,
    consumedOneShotIds: source.consumedOneShotIds,
  ), isTrue);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  Future<(SuroyCampaignState, SuroyTraySnapshot)> committed() async {
    await _seedReachedCourt();
    final next = await const SuroyBook1TributeCommitService().commit(
      campaign: _campaign(), tray: _tray, party: _party(), runtime: _runtime(),
    );
    return (next.campaign, next.tray);
  }

  Future<void> win(SuroyCampaignState campaign, SuroyTraySnapshot tray) async {
    const handoff = SuroyBook1KaptanClimaxHandoffService();
    await handoff.begin(campaign: campaign, tray: tray);
    await handoff.act(campaign: campaign, tray: tray,
        action: SuroyBakunawaActionKind.castHolyRain);
    await handoff.act(campaign: campaign, tray: tray,
        action: SuroyBakunawaActionKind.fullWaterBlast);
    await handoff.act(campaign: campaign, tray: tray,
        action: SuroyBakunawaActionKind.castHolyRain);
    await handoff.act(campaign: campaign, tray: tray,
        action: SuroyBakunawaActionKind.fullWaterBlast);
    await handoff.kidlatSuntok(campaign: campaign, tray: tray,
        unitId: 'gaba_bakunawa', visibleHexes: const <int>{26});
  }

  test('Only persisted two-cast victory enters Chapter 20', () async {
    final (campaign, tray) = await committed();
    await expectLater(
      const SuroyBook1ClimaxStoryResultService().commitVictory(
        campaign: campaign, tray: tray),
      throwsStateError,
    );
    expect((await const SuroyPersistenceRepository().loadCampaign()).value
        ?.currentChapterId, 'chapter_19');
    await win(campaign, tray);
    final battle = await const SuroyBook1KaptanClimaxHandoffService().load(
      campaign: campaign, tray: tray,
    );
    expect(battle?.battle.phase, SuroyBakunawaBattlePhase.victory);
    final expected = const SuroyBook1ClimaxStoryResultFactory()
        .commitVictory(campaign: campaign, battle: battle!);
    expect(expected.currentChapterId, 'chapter_20');
    expect(expected.currentStoryNodeId, 'chapter_20_aftermath');
    expect(expected.activeCheckpointId, isNull);
    expect(expected.campaignCompleted, isFalse);
    expect(expected.freeSuroyUnlocked, isFalse);
    final saved = await const SuroyBook1ClimaxStoryResultService()
        .commitVictory(campaign: campaign, tray: tray);
    final restored =
        (await const SuroyPersistenceRepository().loadCampaign()).value;
    expect(restored?.currentStoryNodeId, saved.currentStoryNodeId);
    expect(restored?.endgameResult, 'leviathan_defeated');
    expect(restored?.storyFlags, containsAll(<String>{
      'ch19.kaptan_tribute_committed', 'chapter_19_complete',
      'chapter_20_ready', 'endgame_resolved',
    }));
    expect(restored?.consumedCoinIds, campaign.consumedCoinIds);
    expect((await const SuroyTrayRepository().load()).signature,
        tray.signature);
    await expectLater(
      const SuroyBook1ClimaxStoryResultService().commitVictory(
        campaign: campaign, tray: tray),
      throwsStateError,
    );
  });

  test('Defeat retries the same paid Tribute without moving Story progress',
      () async {
    final (campaign, tray) = await committed();
    const handoff = SuroyBook1KaptanClimaxHandoffService();
    await handoff.begin(campaign: campaign, tray: tray);
    await handoff.act(campaign: campaign, tray: tray,
        action: SuroyBakunawaActionKind.castHolyRain);
    await handoff.act(campaign: campaign, tray: tray,
        action: SuroyBakunawaActionKind.fullWaterBlast);
    for (var i = 0; i < 2; i++) {
      await handoff.act(campaign: campaign, tray: tray,
          action: SuroyBakunawaActionKind.surviveRound);
    }
    final defeated = await handoff.load(campaign: campaign, tray: tray);
    expect(defeated?.battle.phase, SuroyBakunawaBattlePhase.failure);
    expect(defeated?.units, hasLength(9));
    expect(defeated!.units.map((unit) => unit.id).toSet(), hasLength(9));
    await expectLater(
      const SuroyBook1ClimaxStoryResultService().commitVictory(
        campaign: campaign, tray: tray),
      throwsStateError,
    );
    final reset = await handoff.retry(campaign: campaign, tray: tray);
    expect(reset.battle.phase, SuroyBakunawaBattlePhase.holyRainOneReady);
    expect(reset.battle.kaptanGuard, 3);
    expect(reset.units, hasLength(7));
    expect((await const SuroyPersistenceRepository().loadCampaign()).value
        ?.currentChapterId, 'chapter_19');
    expect((await const SuroyTrayRepository().load()).signature,
        tray.signature);
    expect(await const SuroyBook1TributeCommitService().hasValidReceipt(
        campaign: campaign, tray: tray), isTrue);
  });
}
