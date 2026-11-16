import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_book1_tribute_commit_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_tribute_commit.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_kaptan_tribute_farewell_progress.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';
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

const _factory = SuroyBook1TributeCommitFactory();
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

  test('Tribute returns the trio, spends one Coin and retains the Court owners', () {
    final campaign = _campaign();
    final party = _party();
    final runtime = _runtime();
    final result = _factory.commit(
      campaign: campaign, tray: _tray, party: party, runtime: runtime,
    );
    expect(result.participantIds, hasLength(3));
    expect(result.party.activeBeings, isEmpty);
    expect(result.party.beings.values.single.kind, SuroyPlayerBeingKind.kapre);
    expect(result.tray.quantityFor(SuroyKaptanCoinTutorialProgress.coinKey), 0);
    expect(result.campaign.consumedCoinIds,
        contains(SuroyEndgamePrototypeIds.goldCoinItemId));
    expect(result.campaign.storyFlags,
        contains(SuroyBook1TributeCommitFactory.completionFlag));
    var farewell = SuroyKaptanTributeFarewellProgress.read(result.campaign);
    expect(farewell.line, 0);
    expect(farewell.duwendeHex, party.activeBeings
        .singleWhere((being) => being.kind == SuroyPlayerBeingKind.duwende).hex);
    expect(farewell.tikbalangHex, party.activeBeings
        .singleWhere((being) => being.kind == SuroyPlayerBeingKind.tikbalang).hex);
    expect(farewell.aswangHex, party.activeBeings
        .singleWhere((being) => being.kind == SuroyPlayerBeingKind.aswang).hex);
    var nextCampaign = result.campaign;
    for (var line = 1; line <= SuroyKaptanTributeFarewellProgress.lineCount; line++) {
      nextCampaign = farewell.advance(nextCampaign);
      farewell = SuroyKaptanTributeFarewellProgress.read(nextCampaign);
      expect(farewell.line, line);
    }
    expect(farewell.pending, isFalse);
    expect(const SuroyBook1EndgamePhaseCatalog()
            .phaseForCampaign(result.campaign),
        SuroyBook1EndgamePhase.ch19KaptanTributeCinematic);
    expect(result.campaign.currentStoryNodeId, 'chapter_19_kaptan_climax');
    expect(result.runtime.consumedOneShotIds, runtime.consumedOneShotIds);
    expect(result.runtime.traySignature, result.tray.signature);
    expect(identical(result.runtime.pveRuntime, runtime.pveRuntime), isTrue);
    expect(party.activeBeings, hasLength(3));
    expect(_tray.quantityFor(SuroyKaptanCoinTutorialProgress.coinKey), 1);
    expect(() => _factory.commit(
      campaign: result.campaign, tray: result.tray,
      party: result.party, runtime: result.runtime,
    ), throwsStateError);
  });

  test('Durable commit restores exactly once with archived original trio', () async {
    await _seedReachedCourt();
    final service = const SuroyBook1TributeCommitService();
    final result = await service.commit(
      campaign: _campaign(), tray: _tray, party: _party(), runtime: _runtime(),
    );
    await service.recover();
    final persistedCampaign =
        (await const SuroyPersistenceRepository().loadCampaign()).value!;
    final persistedTray = await const SuroyTrayRepository().load();
    final persistedParty = await const SuroyPlayerPartyRepository()
        .loadForMap('siquijor');
    final persistedRuntime =
        await const SuroyBook1EndgameRuntimeStateRepository().loadForPhase(
          SuroyBook1EndgamePhase.ch19KaptanTributeCinematic.name,
        );
    expect(persistedCampaign.activeCheckpointId,
        result.campaign.activeCheckpointId);
    expect(persistedTray.signature, result.tray.signature);
    expect(persistedParty?.party.activeBeings, isEmpty);
    expect(persistedParty?.traySignature, persistedTray.signature);
    expect(persistedRuntime?.traySignature, persistedTray.signature);
    expect(persistedRuntime?.consumedOneShotIds, result.runtime.consumedOneShotIds);
    expect(await service.hasValidReceipt(
      campaign: persistedCampaign, tray: persistedTray,
    ), isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(SuroyBook1TributeCommitService.journalKey), isFalse);
    expect(await const SuroyBook1EndgameEncounterRepository().loadForPhase(
      SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal.name,
    ), isNotNull);
    await expectLater(service.commit(
      campaign: result.campaign, tray: result.tray,
      party: result.party, runtime: result.runtime,
    ), throwsStateError);
  });

  test('Interrupted partial write restores all five owners before resume', () async {
    await _seedReachedCourt();
    final prefs = await SharedPreferences.getInstance();
    final keys = <String>[
      SuroyPersistenceKeys.campaign,
      SuroyTrayRepository.storageKey,
      const SuroyPlayerPartyRepository().storageKeyForMap('siquijor'),
      SuroyBook1EndgameEncounterRepository.storageKeyForPhase(
        SuroyBook1EndgamePhase.ch19KaptanTributeCinematic.name,
      ),
      SuroyBook1TributeCommitService.receiptKey,
    ];
    final before = <String, String?>{
      for (final key in keys) key: prefs.getString(key),
    };
    await prefs.setString(SuroyBook1TributeCommitService.journalKey,
        jsonEncode(<String, Object>{'version': 1, 'before': before}));
    for (final key in keys) {
      await prefs.setString(key, 'interrupted write');
    }
    await const SuroyBook1TributeCommitService().recover();
    for (final key in keys) {
      expect(prefs.getString(key), before[key]);
    }
    expect(prefs.containsKey(SuroyBook1TributeCommitService.journalKey), isFalse);
    expect((await const SuroyPersistenceRepository().loadCampaign()).value
        ?.activeCheckpointId, _campaign().activeCheckpointId);
  });

  test('A changed stored Coin prevents Tribute without touching saved owners', () async {
    await _seedReachedCourt();
    final changed = _tray.withQuantity(
        SuroyKaptanCoinTutorialProgress.coinKey, 0);
    expect((await const SuroyTrayRepository().saveAtCheckpoint(
      snapshot: changed, campaign: _campaign(),
    )).saved, isTrue);
    final prefs = await SharedPreferences.getInstance();
    final originalCampaign = prefs.getString(SuroyPersistenceKeys.campaign);
    await expectLater(const SuroyBook1TributeCommitService().commit(
      campaign: _campaign(), tray: _tray, party: _party(), runtime: _runtime(),
    ), throwsStateError);
    expect(prefs.getString(SuroyPersistenceKeys.campaign), originalCampaign);
    expect((await const SuroyTrayRepository().load()).signature,
        changed.signature);
    expect(prefs.containsKey(SuroyBook1TributeCommitService.journalKey), isFalse);
  });
}
