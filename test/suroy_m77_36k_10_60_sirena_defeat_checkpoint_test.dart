import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_siquijor_sirena_defeat_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_siquijor_sirena_defeat.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_story_access_registry.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_repository.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_combatant.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_siquijor_sirena_progression.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_turn_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_boss_combat.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_state.dart';

const _factory = SuroyBook1SiquijorSirenaDefeatFactory();
const _sourcePhase = SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss;
const _phase = SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated;

SuroyCampaignState sourceCampaign() =>
    const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
      campaign: const SuroyCampaignState(
        campaignId: 'suroy_story',
        currentChapterId: 'chapter_17',
        currentStoryNodeId: 'book1_endgame_siquijor_hold',
        storyFlags: {'keep.flag'},
      ),
      phase: _sourcePhase,
    );

SuroyPlayerPartyState reachedParty() =>
    const SuroyBook1EndgameAuthoredParty().ensureSiquijorOpening(
      const SuroyPlayerPartyState(),
    );

SuroyBook1EndgameDecodedRuntimeState reachedRuntime() {
  final party = reachedParty();
  final entry = const SuroyBook1SiquijorSirenaProgression().enter(
    pve: const SuroyPveRuntimeState(),
    bossSkills:
        const SuroyBook1BossSkillState(),
    party: party,
    accessibleHexes: {for (var hex = 0; hex < 30; hex++) hex},
    difficulty: SuroyEncounterDifficulty.hard,
  );
  final defeated = const SuroyPveRuntime().damageBook1Boss(
    state: entry.pve,
    runtimeId: SuroyBook1SiquijorSirenaProgression.runtimeId,
    damage: SuroySirenaBossProfile.maxHp,
    round: 11,
  );
  return SuroyBook1EndgameDecodedRuntimeState(
    canonicalPhaseId: _sourcePhase.name,
    mapId: SuroyBook1MapIds.siquijor,
    traySignature: 'reached.tray',
    objective: null,
    pressure: const SuroyObjectivePressureState(),
    pveRuntime: defeated,
    combatTurn: SuroyPveTurnState.begin(
      party.activeBeings.map((being) => being.runtimeId),
    ),
    pveStatus: const SuroyPveStatusState().disableMovementForTurns(
      SuroyBook1SiquijorSirenaProgression.runtimeId,
      2,
    ),
    book1BossSkill: entry.bossSkills,
    aswangSkill: const SuroyAswangSkillState(),
    tikbalangSkill: const SuroyTikbalangSkillState(),
    kapreSkill: const SuroyKapreSkillState(),
    playerManananggalSkill: const SuroyManananggalSkillState(),
    sirenaSkill: const SuroySirenaSkillState(),
    duwendeSkill: const SuroyDuwendeSkillState(),
    endgameActionsRemaining: 2,
    consumedOneShotIds: const {'ch16.teleport.biringan_to_siquijor'},
  );
}

class _Writes {
  String? fail;
  final log = <String>[];
  bool hit(String stage) {
    log.add(stage);
    return fail == stage;
  }
}

class _PartyWrites extends SuroyPlayerPartyRepository {
  _PartyWrites(this.writes);
  final _Writes writes;
  @override
  Future<bool> saveForMap({
    required String mapId,
    required String traySignature,
    required SuroyPlayerPartyState party,
  }) async {
    if (writes.hit('party')) return false;
    return super.saveForMap(
      mapId: mapId,
      traySignature: traySignature,
      party: party,
    );
  }
}

class _EncounterWrites extends SuroyBook1EndgameEncounterRepository {
  _EncounterWrites(this.writes);
  final _Writes writes;
  @override
  Future<bool> save(SuroyBook1EndgameEncounterSnapshot snapshot) async {
    if (writes.hit('encounter')) return false;
    return super.save(snapshot);
  }
}

class _CampaignWrites extends SuroyPersistenceRepository {
  _CampaignWrites(this.writes);
  final _Writes writes;
  SuroyBook1EndgameDecodedRuntimeState? destinationRuntime;
  @override
  Future<void> saveCampaign(SuroyCampaignState campaign) async {
    destinationRuntime = await const SuroyBook1EndgameRuntimeStateRepository()
        .loadForPhase(_phase.name);
    if (writes.hit('checkpoint')) {
      throw StateError('Injected checkpoint failure');
    }
    await super.saveCampaign(campaign);
  }
}

Future<void> tick(WidgetTester tester, [int frames = 40]) async {
  for (var frame = 0; frame < frames; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  test('K60 prepares one clean post-boss runtime without resetting owners', () {
    final reached = reachedRuntime();
    final party = reachedParty();
    final next = _factory.prepare(
      campaign: sourceCampaign(),
      party: party,
      reached: reached,
    );

    expect(next.party, same(party));
    expect(next.campaign.activeCheckpointId, 'ch17.siquijor.sirena_defeated');
    expect(next.campaign.currentStoryNodeId, 'book1_endgame_siquijor_hold');
    expect(next.campaign.storyFlags, contains('keep.flag'));
    expect(next.runtime.canonicalPhaseId, _phase.name);
    expect(next.runtime.objective, isNull);
    expect(next.runtime.pveRuntime!.book1Bosses, isEmpty);
    expect(next.runtime.pveRuntime!.activeEnemies, isEmpty);
    expect(next.runtime.book1BossSkill!.sirenaEncounterByBoss, isEmpty);
    expect(next.runtime.pveStatus!.byEnemyId,
        isNot(contains(SuroyBook1SiquijorSirenaProgression.runtimeId)));
    expect(next.runtime.aswangSkill, same(reached.aswangSkill));
    expect(next.runtime.tikbalangSkill, same(reached.tikbalangSkill));
    expect(next.runtime.kapreSkill, same(reached.kapreSkill));
    expect(next.runtime.playerManananggalSkill,
        same(reached.playerManananggalSkill));
    expect(next.runtime.sirenaSkill, same(reached.sirenaSkill));
    expect(next.runtime.duwendeSkill, same(reached.duwendeSkill));
    expect(next.runtime.combatTurn, same(reached.combatTurn));
    expect(next.runtime.endgameActionsRemaining, 2);
    expect(next.runtime.consumedOneShotIds,
        {'ch16.teleport.biringan_to_siquijor'});
    final access = const SuroyBook1StoryAccessRegistry().resolve(
      mapId: SuroyBook1MapIds.siquijor,
      campaign: next.campaign,
    );
    expect(access.accessibleHexes, hasLength(30));
    expect(_factory.acceptsResume(next.runtime,
        traySignature: 'reached.tray'), isTrue);
    expect(_factory.acceptsResume(next.runtime,
        traySignature: 'wrong'), isFalse);
  });

  test('K60 rejects an active Sirena, missing owner, or wrong source phase', () {
    final reached = reachedRuntime();
    final boss = reached.pveRuntime!.book1Bosses.values.single;
    final active = SuroyPveRuntimeState(
      enemies: reached.pveRuntime!.enemies,
      book1Bosses: {
        boss.runtimeId: boss.copyWith(
          hp: 1,
          status: SuroyBook1BossCombatantStatus.active,
        ),
      },
      waves: reached.pveRuntime!.waves,
      completedWaveIds: reached.pveRuntime!.completedWaveIds,
      nextRuntimeOrdinal: reached.pveRuntime!.nextRuntimeOrdinal,
    );
    expect(_factory.canComplete(SuroyBook1EndgameDecodedRuntimeState(
      canonicalPhaseId: reached.canonicalPhaseId,
      mapId: reached.mapId,
      traySignature: reached.traySignature,
      objective: reached.objective,
      pressure: reached.pressure,
      pveRuntime: active,
      combatTurn: reached.combatTurn,
      pveStatus: reached.pveStatus,
      book1BossSkill: reached.book1BossSkill,
      aswangSkill: reached.aswangSkill,
      tikbalangSkill: reached.tikbalangSkill,
      kapreSkill: reached.kapreSkill,
      playerManananggalSkill: reached.playerManananggalSkill,
      sirenaSkill: reached.sirenaSkill,
      duwendeSkill: reached.duwendeSkill,
      endgameActionsRemaining: reached.endgameActionsRemaining,
      consumedOneShotIds: reached.consumedOneShotIds,
    )), isFalse);
    expect(() => _factory.prepare(
      campaign: const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
        campaign: sourceCampaign(),
        phase: SuroyBook1EndgamePhase.ch17SiquijorHoldGround,
      ),
      party: reachedParty(),
      reached: reached,
    ), throwsStateError);
  });

  for (final failure in <String?>[null, 'party', 'encounter', 'checkpoint']) {
    test('K60 destination-before-checkpoint commit and retry: $failure',
        () async {
      SharedPreferences.setMockInitialValues({});
      await const SuroyPersistenceRepository().saveCampaign(sourceCampaign());
      final writes = _Writes()..fail = failure;
      final campaignWrites = _CampaignWrites(writes);
      final service = SuroyBook1SiquijorSirenaDefeatService(
        partyRepository: _PartyWrites(writes),
        runtimeRepository: SuroyBook1EndgameRuntimeStateRepository(
          snapshotRepository: _EncounterWrites(writes),
        ),
        campaignRepository: campaignWrites,
      );
      final next = _factory.prepare(
        campaign: sourceCampaign(),
        party: reachedParty(),
        reached: reachedRuntime(),
      );
      expect(await service.load(traySignature: 'reached.tray'), isNull);
      await expectLater(
        service.commit(next, isEphemeralQa: true),
        throwsStateError,
      );
      expect(writes.log, isEmpty);

      if (failure != null) {
        await expectLater(service.commit(next), throwsStateError);
        expect(
          (await const SuroyPersistenceRepository().loadCampaign())
              .value!
              .activeCheckpointId,
          sourceCampaign().activeCheckpointId,
        );
        writes.fail = null;
        writes.log.clear();
      }
      await service.commit(next);
      expect(writes.log, ['party', 'encounter', 'checkpoint']);
      expect(campaignWrites.destinationRuntime!.canonicalPhaseId, _phase.name);
      expect(campaignWrites.destinationRuntime!.pveRuntime!.book1Bosses,
          isEmpty);
      expect(
        (await const SuroyPersistenceRepository().loadCampaign())
            .value!
            .activeCheckpointId,
        'ch17.siquijor.sirena_defeated',
      );
      expect(await service.load(traySignature: 'reached.tray'), isNotNull);
      expect(await service.load(
        traySignature: 'reached.tray',
        isEphemeralQa: true,
      ), isNull);
    });
  }

  testWidgets('K60 canonical QA is a clean locked Court and writes nothing',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({'sentinel': 'keep'});

    await tester.pumpWidget(const MaterialApp(
      home: SuroyAdventureHexMapScreen(
        mapId: SuroyBook1MapIds.siquijor,
        storyFacing: true,
        qaPreset: SuroyEndgameQaPreset.canonicalPhase,
        qaCanonicalPhase: _phase,
      ),
    ));
    await tick(tester);

    final hud = tester.widget<SuroyPixelCombatHud>(
      find.byType(SuroyPixelCombatHud),
    );
    expect(hud.objectiveTitle, isNull);
    expect(hud.moveReady, isFalse);
    expect(hud.attackReady, isFalse);
    expect(hud.onPass, isNull);
    final court = tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
    expect(
      court.beings.any((being) =>
          being.instanceId == SuroyBook1SiquijorSirenaProgression.runtimeId),
      isFalse,
    );
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getKeys(), {'sentinel'});
    expect(preferences.getString('sentinel'), 'keep');
  });

  test('K60 live wiring waits for death presentation and owns no next phase', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    expect(source, contains('_book1BossDeathSnapshots.isNotEmpty'));
    expect(source, contains('_openPendingSirenaDefeat();'));
    expect(source, contains('SuroyBook1SiquijorSirenaDefeatService('));
    final block = source.substring(
      source.indexOf('Future<bool> _tryCompleteSiquijorSirenaDefeat()'),
      source.indexOf('void _openPendingSirenaDefeat()'),
    );
    expect(block, isNot(contains('ch17KapreDefeatCinematic')));
  });
}
