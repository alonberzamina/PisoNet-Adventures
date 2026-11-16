import 'package:flutter_test/flutter_test.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_alitaptap_battlefield_reveal.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_balete_coin_discovery.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_revealed_court_refusal.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_tribute_precommit.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_kaptan_coin_tutorial_progress.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_revealed_court_refusal_progress.dart';
import 'package:pisonet_adventures/features/suroy/domain/tribute_transaction.dart';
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

const _factory = SuroyBook1TributePrecommitFactory();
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

void main() {
  test('Armed live trio locks exactly three while preserving all owners', () {
    final campaign = _campaign();
    final party = _party();
    final runtime = _runtime();
    final result = _factory.prepare(
      campaign: campaign, tray: _tray, party: party, runtime: runtime,
    );
    expect(result.transaction.stage, TributeTransactionStage.locked);
    expect(result.participantIds, hasLength(3));
    expect(result.transaction.participantInstanceIds, result.participantIds);
    expect(result.encounter.phase, SuroyEncounterPhase.tributeAvailable);
    expect(result.encounter.activeManifestations.map((being) => being.beingId),
        <String>['aswang', 'tikbalang', 'duwende']);
    for (final being in result.encounter.manifestations) {
      expect(being.state, SuroyManifestationState.battleActive);
      expect(being.currentHex, party.beings[being.instanceId]?.hex);
    }
    expect(result.transaction.resultIdentity.beingId, 'kaptan');
    expect(result.traySignature, _tray.signature);
    expect(_tray.quantityFor(SuroyKaptanCoinTutorialProgress.coinKey), 1);
    expect(campaign.consumedCoinIds, isEmpty);
    expect(runtime.endgameActionsRemaining, 3);
    expect(runtime.traySignature, _tray.signature);
    expect(party.activeBeings, hasLength(3));
  });

  test('A hypothetical transition does not modify the reached live party', () {
    final party = _party();
    final plan = _factory.prepare(
      campaign: _campaign(), tray: _tray, party: party, runtime: _runtime(),
    );
    final transition = const TributeTransactionService().startTransition(
      transaction: plan.transaction, encounter: plan.encounter,
    );
    expect(transition.succeeded, isTrue);
    expect(transition.encounter.manifestations.every((being) =>
        being.state == SuroyManifestationState.becomingTribute), isTrue);
    expect(party.activeBeings, hasLength(3));
    expect(_tray.quantityFor(SuroyKaptanCoinTutorialProgress.coinKey), 1);
  });

  test('Precommit rejects unarmed, missing Coin, stale runtime and lost trio', () {
    final party = _party();
    final runtime = _runtime();
    expect(() => _factory.prepare(
      campaign: _campaign(armed: false), tray: _tray,
      party: party, runtime: runtime,
    ), throwsStateError);
    expect(() => _factory.prepare(
      campaign: _campaign(),
      tray: _tray.withQuantity(SuroyKaptanCoinTutorialProgress.coinKey, 0),
      party: party, runtime: runtime,
    ), throwsStateError);
    expect(() => _factory.prepare(
      campaign: _campaign(), tray: _tray, party: party,
      runtime: _runtime(signature: 'stale'),
    ), throwsStateError);
    final aswang = party.beings.values.singleWhere(
      (being) => being.kind == SuroyPlayerBeingKind.aswang,
    );
    final lost = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        ...party.beings,
        aswang.runtimeId: aswang.copyWith(
          hp: 0, status: SuroyPlayerBeingStatus.defeated,
        ),
      },
      nextOrdinal: party.nextOrdinal,
    );
    expect(() => _factory.prepare(
      campaign: _campaign(), tray: _tray, party: lost, runtime: runtime,
    ), throwsStateError);
    expect(party.activeBeings, hasLength(3));
  });
}
