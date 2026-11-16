import 'dart:io';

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
import 'package:pisonet_adventures/features/suroy/domain/suroy_trio_last_stand_endurance.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_trio_last_stand_progress.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_trio_last_stand_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';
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

const _factory = SuroyBook1TrioLastStandFactory();

SuroyPlayerPartyState _openingParty() =>
    const SuroyBook1EndgameAuthoredParty().ensureSiquijorOpening(
      const SuroyPlayerPartyState(),
    );

SuroyCampaignState _sourceCampaign() =>
    const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
      campaign: const SuroyCampaignState(
        campaignId: 'suroy_story',
        currentChapterId: 'chapter_17',
        currentStoryNodeId: 'book1_endgame_siquijor_hold',
      ),
      phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated,
    );

SuroyBook1EndgameDecodedRuntimeState _sourceRuntime() {
  final party = _openingParty();
  return SuroyBook1EndgameDecodedRuntimeState(
    canonicalPhaseId:
        SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated.name,
    mapId: SuroyBook1MapIds.siquijor,
    traySignature: 'k64.trio.endurance.tray',
    objective: null,
    pressure: const SuroyObjectivePressureState(),
    pveRuntime: const SuroyPveRuntimeState(nextRuntimeOrdinal: 40),
    combatTurn: SuroyPveTurnState(
      round: 18,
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
    endgameActionsRemaining: 5,
    consumedOneShotIds: const <String>{},
  );
}

SuroyBook1KapreDefeatCinematic _completedKapreScene() {
  const factory = SuroyBook1KapreDefeatCinematicFactory();
  var scene = factory.prepare(
    campaign: _sourceCampaign(),
    party: _openingParty(),
    reached: _sourceRuntime(),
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

SuroyBook1TrioLastStand _enteredLastStand() {
  final completed = _completedKapreScene();
  return _factory.prepare(
    campaign: completed.campaign,
    party: completed.party,
    reached: completed.runtime,
    seed: 64,
  );
}

SuroyBook1EndgameDecodedRuntimeState _withPve(
  SuroyBook1EndgameDecodedRuntimeState source,
  SuroyPveRuntimeState pve,
) =>
    SuroyBook1EndgameDecodedRuntimeState(
      canonicalPhaseId: source.canonicalPhaseId,
      mapId: source.mapId,
      traySignature: source.traySignature,
      objective: source.objective,
      pressure: source.pressure,
      pveRuntime: pve,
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
    );

SuroyBook1TrioLastStand _defeatCurrentPressure(
  SuroyBook1TrioLastStand current,
) {
  var pve = current.runtime.pveRuntime!;
  for (final enemy in pve.activeEnemies.toList(growable: false)) {
    pve = const SuroyPveRuntime().defeatEnemy(pve, enemy.runtimeId);
  }
  return SuroyBook1TrioLastStand(
    campaign: current.campaign,
    party: current.party,
    runtime: _withPve(current.runtime, pve),
  );
}

void main() {
  test('K64 gives every response two separate authored pressure beats', () {
    var lastStand = _enteredLastStand();
    expect(SuroyBook1TrioLastStandProfile.pressure.waves, hasLength(6));

    for (var completedBeat = 0; completedBeat < 6; completedBeat++) {
      final before =
          SuroyTrioLastStandEnduranceProgress.read(lastStand.campaign);
      expect(lastStand.runtime.pveRuntime!.activeEnemies, hasLength(2));
      expect(
        lastStand.runtime.pveRuntime!.waves,
        contains(SuroyBook1TrioLastStandProfile.waveIdFor(
          response: before.activeResponse,
          pressureBeat: before.activePressureBeat,
        )),
      );

      lastStand = _defeatCurrentPressure(lastStand);
      lastStand = _factory.completePressureBeat(
        campaign: lastStand.campaign,
        party: lastStand.party,
        reached: lastStand.runtime,
        seed: 64,
      );
    }

    expect(
      SuroyTrioLastStandProgress.read(lastStand.campaign).responsesCompleted,
      3,
    );
    expect(lastStand.runtime.pveRuntime!.activeEnemies, isEmpty);
    expect(
      lastStand.runtime.pveRuntime!.waves.keys
          .where((id) => id.startsWith(
                SuroyBook1TrioLastStandProfile.pressureId,
              )),
      hasLength(6),
    );
  });

  test('K64 cannot skip a living pressure beat with Pass', () {
    final entered = _enteredLastStand();
    expect(
      () => _factory.completePressureBeat(
        campaign: entered.campaign,
        party: entered.party,
        reached: entered.runtime,
        seed: 64,
      ),
      throwsStateError,
    );
    expect(
      SuroyTrioLastStandProgress.read(entered.campaign).responsesCompleted,
      0,
    );
  });

  test('K64 persists one endurance cursor and migrates legacy progress', () {
    final entered = _enteredLastStand();
    final initial =
        SuroyTrioLastStandEnduranceProgress.read(entered.campaign);
    expect(initial.activeResponse, 1);
    expect(initial.activePressureBeat, 1);
    expect(initial.nanaiHintsDelivered, 1);
    expect(
      entered.campaign.storyFlags
          .where((flag) => flag.startsWith(
                SuroyTrioLastStandEnduranceProgress.prefix,
              )),
      hasLength(1),
    );

    final legacy = const SuroyTrioLastStandProgress(
      responsesCompleted: 1,
    ).stamp(_sourceCampaign());
    final migrated = SuroyTrioLastStandEnduranceProgress.read(legacy);
    expect(migrated.activeResponse, 2);
    expect(migrated.activePressureBeat, 1);
    expect(migrated.nanaiHintsDelivered, 2);
  });

  test('K64 has exactly three response-boundary Nanai hints', () {
    expect(SuroyTrioLastStandNanaiHints.messages, hasLength(3));
    expect(
      SuroyTrioLastStandNanaiHints.forResponse(1),
      contains('Do not scatter'),
    );
    expect(
      SuroyTrioLastStandNanaiHints.forResponse(2),
      allOf(contains('nearest threat'), contains('move together')),
    );
    expect(
      SuroyTrioLastStandNanaiHints.forResponse(3),
      allOf(contains('final response'), contains('tear away the fog')),
    );
  });

  test('K64 saves the second beat before updating the campaign cursor',
      () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final completed = _completedKapreScene();
    await const SuroyPersistenceRepository().saveCampaign(completed.campaign);
    final entered = _factory.prepare(
      campaign: completed.campaign,
      party: completed.party,
      reached: completed.runtime,
      seed: 64,
    );
    const service = SuroyBook1TrioLastStandService();
    await service.commitEntry(entered);

    final cleared = _defeatCurrentPressure(entered);
    final secondBeat = _factory.completePressureBeat(
      campaign: cleared.campaign,
      party: cleared.party,
      reached: cleared.runtime,
      seed: 64,
    );
    await service.commitPressureBeat(
      secondBeat,
      previousParty: entered.party,
      previousRuntime: entered.runtime,
    );

    final campaign =
        (await const SuroyPersistenceRepository().loadCampaign()).value!;
    final endurance = SuroyTrioLastStandEnduranceProgress.read(campaign);
    expect(endurance.activeResponse, 1);
    expect(endurance.activePressureBeat, 2);
    expect(
      SuroyTrioLastStandProgress.read(campaign).responsesCompleted,
      0,
    );
    final restored =
        await service.load(traySignature: 'k64.trio.endurance.tray');
    expect(restored, isNotNull);
    expect(
      restored!.pveRuntime!.waves,
      contains(
        'book1.endgame.siquijor.trio_last_stand.response.1.beat.2',
      ),
    );
  });

  test('K64 endurance remains while K68 owns the next handoff', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final milestone = screen.substring(
      screen.indexOf('// M77.36K.10.64:'),
      screen.indexOf('// M77.36K.10.64 END:'),
    );

    expect(milestone, contains('completePressureBeat('));
    expect(milestone, contains('commitCombatRound('));
    expect(milestone, contains('commitPressureBeat('));
    expect(milestone, contains('SuroyTrioLastStandNanaiHints'));
    expect(milestone, isNot(contains('_tryEnterCoinShineFogClear')));
    expect(milestone, isNot(contains('Gold Kaptan Coin')));
    expect(screen, contains('_tryEnterAlitaptapBattlefieldReveal'));
    expect(screen, isNot(contains('SuroyCoinShineCourtOverlay(')));
    expect(screen, isNot(contains('SuroyGabaBeingKind.manananggal')));
  });
}
