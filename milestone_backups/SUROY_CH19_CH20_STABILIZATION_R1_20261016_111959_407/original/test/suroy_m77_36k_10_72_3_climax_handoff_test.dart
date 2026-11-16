import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_book1_tribute_commit_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_kaptan_climax_handoff_service.dart';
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
    final result = await const SuroyBook1TributeCommitService().commit(
      campaign: _campaign(), tray: _tray, party: _party(), runtime: _runtime(),
    );
    return (result.campaign, result.tray);
  }

  test('Stabilization R1 persists later waves and sequence interruptions', () async {
    final (campaign, tray) = await committed();
    const handoff = SuroyBook1KaptanClimaxHandoffService();
    await handoff.begin(campaign: campaign, tray: tray);
    for (var i = 0; i < 2; i++) {
      await handoff.act(campaign: campaign, tray: tray,
          action: SuroyBakunawaActionKind.castHolyRain);
      await handoff.act(campaign: campaign, tray: tray,
          action: SuroyBakunawaActionKind.fullWaterBlast);
    }
    for (var wave = 3; wave <= 6; wave++) {
      final spawned = await handoff.act(campaign: campaign, tray: tray,
          action: SuroyBakunawaActionKind.castHolyRain);
      final restored = (await handoff.load(campaign: campaign, tray: tray))!;
      expect(restored.battle.activeWave, wave);
      expect(restored.activeUnits.map((u) => u.id),
          spawned.activeUnits.map((u) => u.id));
      await handoff.act(campaign: campaign, tray: tray,
          action: SuroyBakunawaActionKind.castHolyRain);
    }
    final spawned = await handoff.act(campaign: campaign, tray: tray,
        action: SuroyBakunawaActionKind.castHolyRain);
    final target = spawned.activeUnits.first;
    await handoff.kidlatSuntok(campaign: campaign, tray: tray,
        unitId: target.id, visibleHexes: <int>{target.hex});
    final restored = (await handoff.load(campaign: campaign, tray: tray))!;
    expect(restored.battle.holyRainCasts, 0);
    expect(restored.kidlatStrikeCount, 1);
    expect(restored.defeatedUnitIds, contains(target.id));
    await handoff.act(campaign: campaign, tray: tray,
        action: SuroyBakunawaActionKind.castHolyRain);
    expect((await handoff.load(campaign: campaign, tray: tray))
        ?.pendingBakunawaTurn, isTrue);
  });

  test('Opening preserves Nanai’s revealed army through Continue Story', () async {
    final (campaign, tray) = await committed();
    const handoff = SuroyBook1KaptanClimaxHandoffService();
    expect(await handoff.load(campaign: campaign, tray: tray), isNull);
    final before = await SharedPreferences.getInstance();
    final originalCampaign = before.getString(SuroyPersistenceKeys.campaign);
    final originalTray = before.getString(SuroyTrayRepository.storageKey);
    final originalParty = before.getString(
        const SuroyPlayerPartyRepository().storageKeyForMap('siquijor'));
    final battle = await handoff.begin(campaign: campaign, tray: tray);
    expect(battle.battle.phase, SuroyBakunawaBattlePhase.holyRainOneReady);
    expect(battle.battle.round, 1);
    expect(battle.battle.activeWave, 1);
    expect(battle.battle.kaptanGuard, 3);
    expect(battle.units, hasLength(7));
    expect(battle.units.map((unit) => unit.hex).toList(),
        <int>[18, 20, 22, 24, 25, 27, 29]);
    expect(battle.kaptanHex, 1);
    final raw = before.getString(SuroyBook1KaptanClimaxHandoffService.storageKey);
    expect(raw, isNotNull);
    final resumed = await handoff.load(campaign: campaign, tray: tray);
    expect(resumed?.battle.phase, battle.battle.phase);
    expect(resumed?.units.map((unit) => unit.id),
        battle.units.map((unit) => unit.id));
    await handoff.begin(campaign: campaign, tray: tray);
    expect(before.getString(SuroyBook1KaptanClimaxHandoffService.storageKey),
        raw);
    expect(before.getString(SuroyPersistenceKeys.campaign), originalCampaign);
    expect(before.getString(SuroyTrayRepository.storageKey), originalTray);
    expect(before.getString(
        const SuroyPlayerPartyRepository().storageKeyForMap('siquijor')),
        originalParty);
  });

  test('Continue Story moves a prior R1 wave back behind Bakunawa', () async {
    final (campaign, tray) = await committed();
    const handoff = SuroyBook1KaptanClimaxHandoffService();
    await handoff.begin(campaign: campaign, tray: tray);
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonDecode(prefs.getString(
        SuroyBook1KaptanClimaxHandoffService.storageKey)!)
        as Map<String, dynamic>;
    raw['units'] = <Map<String, Object>>[
      <String, Object>{'id': 'wave1_duwende_0', 'beingId': 'duwende',
        'hex': 2, 'wave': 1, 'aspect': 'frenzied'},
      <String, Object>{'id': 'wave1_duwende_1', 'beingId': 'duwende',
        'hex': 5, 'wave': 1, 'aspect': 'frenzied'},
    ];
    await prefs.setString(SuroyBook1KaptanClimaxHandoffService.storageKey,
        jsonEncode(raw));
    final resumed = await handoff.load(campaign: campaign, tray: tray);
    expect(resumed!.activeUnits.map((unit) => unit.hex).toList(),
        <int>[18, 20, 22, 24, 25, 27, 29]);
    expect(resumed.battle.round, 1);
    expect(resumed.battle.kaptanGuard, 3);
  });

  test('Kidlat Suntok saves one defeated visible unit and its round limit', () async {
    final (campaign, tray) = await committed();
    const handoff = SuroyBook1KaptanClimaxHandoffService();
    final opened = await handoff.begin(campaign: campaign, tray: tray);
    final target = opened.activeUnits.first;
    final hidden = await handoff.kidlatSuntok(
      campaign: campaign, tray: tray, unitId: target.id,
      visibleHexes: const <int>{},
    );
    expect(hidden.defeatedUnitIds, isEmpty);
    final after = await handoff.kidlatSuntok(
      campaign: campaign, tray: tray, unitId: target.id,
      visibleHexes: <int>{target.hex},
    );
    expect(after.activeUnits, hasLength(opened.activeUnits.length - 1));
    expect((await handoff.load(campaign: campaign, tray: tray))!
        .defeatedUnitIds, contains(target.id));
    final other = after.activeUnits.first;
    final duplicate = await handoff.kidlatSuntok(
      campaign: campaign, tray: tray, unitId: other.id,
      visibleHexes: <int>{other.hex},
    );
    expect(duplicate.defeatedUnitIds, <String>{target.id});
  });

  test('Absent Tribute receipt and damaged opening fail closed', () async {
    final (campaign, tray) = await committed();
    const handoff = SuroyBook1KaptanClimaxHandoffService();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(SuroyBook1KaptanClimaxHandoffService.storageKey,
        '{"version":1,"phase":"victory"}');
    await expectLater(handoff.load(campaign: campaign, tray: tray),
        throwsStateError);
    await expectLater(handoff.begin(campaign: campaign, tray: tray),
        throwsStateError);
    await prefs.remove(SuroyBook1KaptanClimaxHandoffService.storageKey);
    await prefs.remove(SuroyBook1TributeCommitService.receiptKey);
    await expectLater(handoff.begin(campaign: campaign, tray: tray),
        throwsStateError);
    expect(prefs.containsKey(SuroyBook1KaptanClimaxHandoffService.storageKey),
        isFalse);
  });

  test('Two Holy Rains and finishing Kidlat persist to victory', () async {
    final (campaign, tray) = await committed();
    const handoff = SuroyBook1KaptanClimaxHandoffService();
    var state = await handoff.begin(campaign: campaign, tray: tray);
    expect(state.holyRainReady, isTrue);
    state = await handoff.act(campaign: campaign, tray: tray,
        action: SuroyBakunawaActionKind.castHolyRain);
    expect(state.battle.holyRainCasts, 1);
    expect(state.activeUnits, isEmpty);
    expect(state.defeatedUnitIds.length, 7);
    expect(state.pendingBakunawaTurn, isTrue);
    expect((await handoff.load(campaign: campaign, tray: tray))
        ?.pendingBakunawaTurn, isTrue);
    expect((await handoff.act(campaign: campaign, tray: tray,
        action: SuroyBakunawaActionKind.castHolyRain)).battle.holyRainCasts, 1);
    state = await handoff.act(campaign: campaign, tray: tray,
        action: SuroyBakunawaActionKind.fullWaterBlast);
    expect(state.bakunawaAttackPulse, 1);
    expect(state.activeUnits, hasLength(2));
    expect((await handoff.load(campaign: campaign, tray: tray))?.activeUnits,
        hasLength(2));
    state = await handoff.act(campaign: campaign, tray: tray,
        action: SuroyBakunawaActionKind.castHolyRain);
    expect(state.bakunawaFullyManifested, isTrue);
    expect(state.activeUnits, isEmpty);
    expect(state.battle.kaptanGuard, 2);
    state = await handoff.act(campaign: campaign, tray: tray,
        action: SuroyBakunawaActionKind.fullWaterBlast);
    expect(state.battle.kaptanGuard, 1);
    expect(state.activeUnits, isEmpty);
    expect(state.holyRainReady, isTrue);
    state = await handoff.act(campaign: campaign, tray: tray,
        action: SuroyBakunawaActionKind.castHolyRain);
    expect(state.activeUnits, hasLength(1));
    expect((await handoff.load(campaign: campaign, tray: tray))
        ?.holyRainStrikeCount, 3);
    state = await handoff.act(campaign: campaign, tray: tray,
        action: SuroyBakunawaActionKind.castHolyRain);
    expect(state.activeUnits, isEmpty);
    state = await handoff.kidlatSuntok(campaign: campaign, tray: tray,
        unitId: 'gaba_bakunawa', visibleHexes: const <int>{26});
    expect(state.battle.phase, SuroyBakunawaBattlePhase.victory);
    expect(state.kaptanHex, 26);
    expect(state.battle.holyRainCasts, 2);
    expect((await handoff.load(campaign: campaign, tray: tray))?.battle.phase,
        SuroyBakunawaBattlePhase.victory);
    expect((await handoff.load(campaign: campaign, tray: tray))?.kaptanHex, 26);
    await expectLater(handoff.act(campaign: campaign, tray: tray,
      action: SuroyBakunawaActionKind.surviveRound), throwsStateError);
  });

  test('early Kidlat interrupts the rain sequence across resume', () async {
    final (campaign, tray) = await committed();
    const handoff = SuroyBook1KaptanClimaxHandoffService();
    var state = await handoff.begin(campaign: campaign, tray: tray);
    state = await handoff.kidlatSuntok(campaign: campaign, tray: tray,
        unitId: 'gaba_bakunawa', visibleHexes: const <int>{26});
    expect(state.kidlatStrikeCount, 1);
    state = await handoff.act(campaign: campaign, tray: tray,
        action: SuroyBakunawaActionKind.castHolyRain);
    state = await handoff.act(campaign: campaign, tray: tray,
        action: SuroyBakunawaActionKind.fullWaterBlast);
    expect(state.activeUnits, hasLength(2));
    state = await handoff.kidlatSuntok(campaign: campaign, tray: tray,
        unitId: 'gaba_bakunawa', visibleHexes: const <int>{26});
    final resumed = await handoff.load(campaign: campaign, tray: tray);
    expect(resumed?.kidlatStrikeCount, 2);
    expect(resumed?.holyRainStrikeCount, 1);
    expect(resumed?.battle.holyRainCasts, 0);
    expect(resumed?.battle.phase, SuroyBakunawaBattlePhase.holyRainOneReady);
    expect(resumed?.activeUnits, hasLength(2));
    expect(resumed?.kaptanHex, 1);
  });
}
