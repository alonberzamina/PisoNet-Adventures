import 'dart:math' as math;
import 'support/suroy_k50_bakho_driver.dart';
import 'support/suroy_k32_introduction_driver.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_tiyanak_introduction_progress.dart';
import 'support/suroy_k30_cinematic_driver.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_exploration_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_runtime_controller.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_repository.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_turn_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_contract.dart';
import 'package:pisonet_adventures/features/suroy/tray/data/suroy_tray_repository.dart';
import 'package:pisonet_adventures/features/suroy/tray/domain/suroy_tray_snapshot.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_chapter_route.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_story_gaba_spawn_runtime.dart';

import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_davao_tiyanak_progression.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';

const _bossPhase = SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss;
const _holdPhase = SuroyBook1EndgamePhase.ch16DavaoHoldGround;
const _bossId = SuroyBook1DavaoTiyanakProgression.runtimeId;
const _bossHpAfterHagis = 35 - SuroyTikbalangSkillContract.hagisSangaDamage;
const _tray = SuroyTraySnapshot(coinQuantities: <String, int>{
  'being:aswang': 1, 'being:duwende': 1, 'being:tikbalang': 1, 'being:kapre': 1,
});
const _consumed = <String>{'ch16.teleport.siquijor_to_davao'};

class _CampaignWrites extends SuroyPersistenceRepository {
  bool failBossWrite = false;
  int bossWrites = 0;
  int bossCommits = 0;
  int injectedFailures = 0;
  final beforeBossWrite = <({
    SuroyBook1EndgameDecodedRuntimeState? runtime,
    SuroyPlayerPartySnapshot? party,
  })>[];

  @override
  Future<void> saveCampaign(SuroyCampaignState campaign) async {
    final isBoss = const SuroyBook1EndgamePhaseCatalog()
        .phaseForCampaign(campaign) == _bossPhase;
    if (isBoss) {
      bossWrites++;
      final destination = await const SuroyBook1EndgameRuntimeStateRepository()
          .loadForPhase(_bossPhase.name);
      final party = await const SuroyPlayerPartyRepository().loadForMap('davao');
      // Observe ordering here. Flutter assertions run in the awaited test body,
      // outside the runtime's persistence-error catch and any active pump scope.
      beforeBossWrite.add((runtime: destination, party: party));
      if (failBossWrite) {
        injectedFailures++;
        throw StateError('Injected campaign write failure.');
      }
    }
    await super.saveCampaign(campaign);
    if (isBoss) bossCommits++;
  }
}

void _expectCheckpointPrerequisites(_CampaignWrites writes, int attempts) {
  expect(writes.beforeBossWrite, hasLength(attempts));
  for (final observed in writes.beforeBossWrite) {
    expect(observed.runtime, isNotNull,
        reason: 'Destination runtime must precede checkpoint.');
    expect(observed.runtime!.pveRuntime!.book1Bosses[_bossId], isNotNull);
    expect(observed.party, isNotNull,
        reason: 'Authoritative party must precede checkpoint.');
    expect(observed.runtime!.traySignature, observed.party!.traySignature);
  }
}

class _NoQaPartyStorage extends SuroyPlayerPartyRepository {
  @override
  Future<SuroyPlayerPartySnapshot?> loadForMap(String mapId) async =>
      throw StateError('QA read player party storage.');
  @override
  Future<bool> saveForMap({required String mapId, required String traySignature,
    required SuroyPlayerPartyState party}) async =>
      throw StateError('QA wrote player party storage.');
}

Future<({String attackerId, String targetId})> _seed({bool bossPhase = false}) async {
  var party = const SuroyBook1EndgameAuthoredParty().ensureDavaoOpening(
    const SuroyPlayerPartyState(),
  );
  final attacker = party.activeBeings.singleWhere((b) => b.kind == SuroyPlayerBeingKind.tikbalang);
  // Reached state, using the same party owner; no injected combat algorithm.
  party = const SuroyPlayerPartyRuntime().move(
    state: party, runtimeId: attacker.runtimeId, destinationHex: 20,
  );
  var pve = const SuroyPveRuntimeState();
  var pressure = const SuroyObjectivePressureState();
  var objective = const SuroyStoryObjectiveRuntimeController()
      .begin(SuroyBook1EndgameDavaoProfile.objective);
  String targetId = '';
  for (var sequence = 1; sequence <= 3; sequence++) {
    final step = const SuroyStoryObjectiveRuntimeController().completeHoldCombatRound(
      definition: SuroyBook1EndgameDavaoProfile.objective, state: objective,
      completedCombatRound: sequence, currentHex: 15,
    );
    final emitted = const SuroyObjectivePressureEngine().resolve(
      profile: SuroyBook1EndgameDavaoProfile.pressure, state: pressure,
      trigger: step.pressureTrigger!, progressSequence: step.pressureSequence,
    );
    final spawned = const SuroyStoryGabaSpawnRuntime().applyDirective(
      state: pve, directive: emitted.directives.single,
      spawnCandidates: <int>[26, 28], seed: 0,
    );
    expect(spawned.spawned, hasLength(2));
    pve = spawned.state;
    for (final enemy in spawned.spawned) {
      if (sequence == 3 && enemy.being == SuroyGabaBeingKind.aswang && !bossPhase) {
        targetId = enemy.runtimeId;
      } else {
        pve = const SuroyPveRuntime().defeatEnemy(pve, enemy.runtimeId);
      }
    }
    pressure = emitted.state;
    objective = step.state;
  }
  final phase = bossPhase ? _bossPhase : _holdPhase;
  if (bossPhase) {
    pve = const SuroyPveRuntime().spawnBook1Boss(
      state: pve, boss: SuroyBook1EndgameBoss.tiyanak, hex: 26, maxHp: 35,
    );
    targetId = _bossId;
  }
  final campaign = const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
    campaign: const SuroyCampaignState(
      campaignId: 'suroy_story', currentChapterId: 'chapter_16',
      currentStoryNodeId: 'stale_projection_input',
      storyFlags: <String>{SuroyBook1EndgameDavaoProfile.completeFlag},
    ), phase: phase,
  );
  SharedPreferences.setMockInitialValues(<String, Object>{
    SuroyPersistenceKeys.campaign: const SuroyPersistenceCodec().encodeCampaign(campaign),
    SuroyTrayRepository.storageKey: jsonEncode(_tray.toJson()),
    '${SuroyPlayerPartyRepository.storagePrefix}davao': jsonEncode(
      SuroyPlayerPartySnapshot(mapId: 'davao', traySignature: _tray.signature, party: party).toJson(),
    ),
    SuroyBook1ExplorationState.persistenceNamespace: const SuroyExplorationCodec().encode(
      SuroyBook1ExplorationState(maps: <String, SuroyMapExplorationState>{
        'davao': SuroyMapExplorationState(mapId: 'davao', currentHex: 15,
          discoveredHexes: List<int>.generate(30, (i) => i).toSet()),
      }),
    ),
  });
  expect(await const SuroyBook1EndgameRuntimeStateRepository().saveRuntime(
    canonicalPhaseId: phase.name, mapId: 'davao', traySignature: _tray.signature,
    objective: objective, pressure: pressure, pveRuntime: pve,
    combatTurn: const SuroyPveTurnState(round: 4), pveStatus: const SuroyPveStatusState(),
    book1BossSkill: const SuroyBook1BossSkillState(), aswangSkill: const SuroyAswangSkillState(),
    tikbalangSkill: const SuroyTikbalangSkillState(), kapreSkill: const SuroyKapreSkillState(),
    playerManananggalSkill: const SuroyManananggalSkillState(), sirenaSkill: const SuroySirenaSkillState(),
    endgameActionsRemaining: 5, consumedOneShotIds: _consumed,
  ), isTrue);
  return (attackerId: attacker.runtimeId, targetId: targetId);
}

void _size(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(1280, 720);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}
SuroyPixelCourt _court(WidgetTester tester) =>
    tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
SuroyPixelCombatHud _hud(WidgetTester tester) =>
    tester.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud));

Future<void> _open(WidgetTester tester, {SuroyPersistenceRepository? repository, String expectedMap = 'davao'}) async {
  final campaign = await const SuroyPersistenceRepository().loadCampaign();
  final route = const SuroyChapterRouteRegistry().resolve(campaign.value);
  expect(route.destinationId, expectedMap);
  await tester.pumpWidget(MaterialApp(home: SuroyAdventureHexMapScreen(
    mapId: route.destinationId, storyFacing: true,
    campaignRepository: repository ?? const SuroyPersistenceRepository(),
  )));
  for (var i = 0; i < 40 && find.byType(SuroyPixelCourt).evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(find.byType(SuroyPixelCourt), findsOneWidget);
  await tester.pump(const Duration(milliseconds: 100));
  expect(tester.takeException(), isNull);
}
Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 3));
  expect(tester.takeException(), isNull);
}
Future<void> _until(WidgetTester tester, Future<bool> Function() condition) async {
  for (var i = 0; i < 80; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (await condition()) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      return;
    }
  }
  final stored = await const SuroyPersistenceRepository().loadCampaign();
  final hud = _hud(tester);
  fail('Timed out waiting for the live Davao commit. '
      'Checkpoint: ${stored.value?.activeCheckpointId}; '
      'objective: ${hud.objectiveTitle} ${hud.objectiveState}; '
      'feedback: ${hud.feedbackMessage}');
}
Future<SuroyBook1EndgameDecodedRuntimeState?> _bossSnapshot() =>
    const SuroyBook1EndgameRuntimeStateRepository().loadForPhase(_bossPhase.name);

class _IntroCampaignWrites extends SuroyPersistenceRepository {
  bool fail = true;
  @override
  Future<void> saveCampaign(SuroyCampaignState campaign) async {
    if (fail && (SuroyTiyanakIntroductionProgress.read(campaign)?.line ?? 0) > 0) {
      throw StateError('Injected introduction save failure');
    }
    await super.saveCampaign(campaign);
  }
}

void main() {
  testWidgets('K32 pending intro blocks combat, retries save, resumes and never rewrites encounter', (tester) async {
    _size(tester);
    final fixture = await _seed(bossPhase: true);
    final original = (await const SuroyPersistenceRepository().loadCampaign()).value!;
    await const SuroyPersistenceRepository().saveCampaign(
      const SuroyTiyanakIntroductionProgress().stamp(original));
    final prefs = await SharedPreferences.getInstance();
    final runtimeKey = SuroyBook1EndgameEncounterRepository.storageKeyForPhase(_bossPhase.name);
    final partyKey = '${SuroyPlayerPartyRepository.storagePrefix}davao';
    final runtimeBytes = prefs.getString(runtimeKey);
    final partyBytes = prefs.getString(partyKey);
    final writes = _IntroCampaignWrites();
    await _open(tester, repository: writes);
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byKey(const Key('k32_tiyanak_introduction')), findsOneWidget);
    expect(_court(tester).controls.canMoveBeing!(fixture.attackerId), isFalse);
    expect(await _court(tester).controls.onAttackRequested!(
      fixture.attackerId, 'tikbalang_branch_throw', _bossId, 26), isFalse);
    final round = _hud(tester).round;
    _hud(tester).onPass!();
    await tester.pump();
    expect(_hud(tester).round, round);
    await tester.tap(find.byKey(const Key('k32_intro_continue')));
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byKey(const Key('k32_save_error')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('k32_speaker'))).data, 'Nanai');
    expect(SuroyTiyanakIntroductionProgress.read(
      (await const SuroyPersistenceRepository().loadCampaign()).value!)!.line, 0);
    writes.fail = false;
    await tester.tap(find.byKey(const Key('k32_intro_continue')));
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.widget<Text>(find.byKey(const Key('k32_speaker'))).data, 'Boy');
    expect(prefs.getString(runtimeKey), runtimeBytes);
    expect(prefs.getString(partyKey), partyBytes);
    await _close(tester);
    await _open(tester);
    await finishK32TiyanakIntroduction(tester, startLine: 1);
    expect(SuroyTiyanakIntroductionProgress.read(
      (await const SuroyPersistenceRepository().loadCampaign()).value!)!.complete, isTrue);
    expect(prefs.getString(runtimeKey), runtimeBytes);
    expect(prefs.getString(partyKey), partyBytes);
    expect(_court(tester).controls.canMoveBeing!(fixture.attackerId), isTrue);
    await _close(tester);
    await _open(tester);
    expect(find.byKey(const Key('k32_tiyanak_introduction')), findsNothing);
    expect(prefs.getString(runtimeKey), runtimeBytes);
    expect(prefs.getString(partyKey), partyBytes);
    await _close(tester);
  });

  testWidgets('last live wave defeat enters Tiyanak without a menu or party reset', (tester) async {
    _size(tester);
    final fixture = await _seed();
    final writes = _CampaignWrites();
    await _open(tester, repository: writes);
    expect(await _bossSnapshot(), isNull);
    expect(_hud(tester).objectiveTitle, 'Hold the Ground');
    final target = (await const SuroyBook1EndgameRuntimeStateRepository()
        .loadForPhase(_holdPhase.name))!.pveRuntime!.enemies[fixture.targetId]!;
    final partyBefore = await const SuroyPlayerPartyRepository().loadForMap('davao');
    expect(await _court(tester).controls.onAttackRequested!(
      fixture.attackerId, 'tikbalang_branch_throw', target.runtimeId, target.hex,
    ), isTrue);
    await _until(tester, () async {
      final campaign = await const SuroyPersistenceRepository().loadCampaign();
      return const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign.value!) == _bossPhase;
    });
    expect(writes.bossWrites, 1);
    expect(writes.bossCommits, 1);
    _expectCheckpointPrerequisites(writes, 1);
    expect(_hud(tester).objectiveTitle, 'Tiyanak');
    final saved = (await _bossSnapshot())!;
    expect(saved.pveRuntime!.book1Bosses[_bossId]!.hex, 1);
    expect(saved.pveRuntime!.book1Bosses[_bossId]!.hp, 35);
    expect(saved.pveRuntime!.enemies.containsKey(_bossId), isFalse);
    expect(saved.pveRuntime!.activeEnemies, hasLength(3));
    expect(saved.book1BossSkill!.tiyanakBakhoUsedBossIds, isEmpty);
    expect(saved.pressure!.emittedWaveIds, hasLength(3));
    expect(saved.endgameActionsRemaining, 4);
    expect(saved.combatTurn!.round, 4);
    expect(saved.consumedOneShotIds, _consumed);
    final partyAfter = await const SuroyPlayerPartyRepository().loadForMap('davao');
    expect(partyAfter!.toJson(), partyBefore!.toJson());
    final preferences = await SharedPreferences.getInstance();
    final key = SuroyBook1EndgameEncounterRepository.storageKeyForPhase(_bossPhase.name);
    final bytes = preferences.getString(key);
    await _close(tester);
    await _open(tester, repository: writes);
    expect(preferences.getString(key), bytes);
    expect(writes.bossWrites, 1);
    expect(writes.bossCommits, 1);
    _expectCheckpointPrerequisites(writes, 1);
    expect(_hud(tester).objectiveTitle, 'Tiyanak');
    expect(_hud(tester).feedbackMessage, isNot(contains('Tiyanak has revealed itself')));
    expect(SuroyTiyanakIntroductionProgress.read(
      (await const SuroyPersistenceRepository().loadCampaign()).value!)!.line, 0);
    expect(_court(tester).controls.canMoveBeing!(fixture.attackerId), isFalse);
    await finishK32TiyanakIntroduction(tester);
    final bossBeforePass = (await _bossSnapshot())!.pveRuntime!.book1Bosses[_bossId]!;
    _hud(tester).onPass!();
    await _until(tester, () async => (await _bossSnapshot())?.combatTurn?.round == 5);
    final moved = (await _bossSnapshot())!;
    final usedBakho=moved.book1BossSkill!.tiyanakBakhoUsedBossIds.contains(_bossId);
    final bossAfterPass = moved.pveRuntime!.book1Bosses[_bossId]!;
    expect(bossAfterPass.runtimeId, bossBeforePass.runtimeId);
    expect(bossAfterPass.boss, bossBeforePass.boss);
    expect(bossAfterPass.hp, bossBeforePass.hp);
    expect(bossAfterPass.isActive, isTrue);
    final opening = moved.pveRuntime!.enemies.values.where(
      (e) => e.waveId == 'book1.tiyanak.opening.$_bossId').toList();
    final additional = moved.pveRuntime!.enemies.values.where(
      (e) => e.waveId == 'book1.tiyanak.bakho.$_bossId').toList();
    expect(opening, hasLength(3));
    expect(additional, hasLength(usedBakho ? 3 : 0));
    expect(moved.pveRuntime!.waves, hasLength(usedBakho ? 5 : 4));
    expect(moved.pveRuntime!.activeEnemies.map((e) => e.hex).toSet().length,
      moved.pveRuntime!.activeEnemies.length);
    expect(moved.pveRuntime!.activeEnemies.any((e) => e.hex == bossAfterPass.hex), isFalse);
    expect(moved.pressure!.emittedWaveIds, saved.pressure!.emittedWaveIds);
    await _close(tester);
  });

  testWidgets('boss damage, Pass and defeat survive normal Story reopen', (tester) async {
    _size(tester);
    final fixture = await _seed(bossPhase: true);
    await _open(tester);
    expect(await _court(tester).controls.onMoveRequested!(fixture.attackerId, 26), isFalse,
        reason: 'An allied Being cannot enter the boss occupied hex.');
    expect(await _court(tester).controls.onAttackRequested!(
      fixture.attackerId, 'tikbalang_branch_throw', _bossId, 26,
    ), isTrue);
    await _until(tester, () async => (await _bossSnapshot())?.endgameActionsRemaining == 4);
    expect((await _bossSnapshot())!.pveRuntime!.book1Bosses[_bossId]!.hp, _bossHpAfterHagis);
    await _close(tester);
    await _open(tester);
    expect(_hud(tester).objectiveProgress, '$_bossHpAfterHagis/35 HP');
    expect(_hud(tester).actionsRemaining, 4);
    _hud(tester).onPass!();
    await _until(tester, () async => (await _bossSnapshot())?.combatTurn?.round == 5);
    final afterPass = (await _bossSnapshot())!;
    expect(afterPass.pveRuntime!.book1Bosses[_bossId]!.hp, _bossHpAfterHagis);
    expect(afterPass.pressure!.emittedWaveIds, hasLength(3));
    await clearK50BakhoSummons(tester, fixture.attackerId);
    final bossHex = afterPass.pveRuntime!.book1Bosses[_bossId]!.hex;
    expect(await _court(tester).controls.onAttackRequested!(
      fixture.attackerId, 'tikbalang_branch_throw', _bossId, bossHex,
    ), isTrue);
    await _until(tester, () async => (await _bossSnapshot())?.pveRuntime?.book1Bosses[_bossId]?.isDefeated ?? false);
    expect((await _bossSnapshot())!.pveRuntime!.book1Bosses[_bossId]!.hp, 0);
    await finishK30TiyanakScene(tester);
    await _close(tester);
    // K.10.28: Continue now follows the committed Biringan checkpoint.
    // Davao's stored defeat remains authoritative and is never respawned.
    await _open(tester, expectedMap: 'biringan');
    expect(_hud(tester).objectiveTitle, 'Hold the Ground');
    expect((await _bossSnapshot())!.pveRuntime!.book1Bosses[_bossId]!.isDefeated, isTrue);
    expect(_court(tester).beings.any((b) => b.instanceId == _bossId), isFalse);
    expect((await _bossSnapshot())!.consumedOneShotIds, _consumed);
    await _close(tester);
  });

  testWidgets('failed checkpoint write preserves old phase and retries on Pass', (tester) async {
    _size(tester);
    final fixture = await _seed();
    final writes = _CampaignWrites()..failBossWrite = true;
    await _open(tester, repository: writes);
    final target = (await const SuroyBook1EndgameRuntimeStateRepository()
        .loadForPhase(_holdPhase.name))!.pveRuntime!.enemies[fixture.targetId]!;
    expect(await _court(tester).controls.onAttackRequested!(
      fixture.attackerId, 'tikbalang_branch_throw', target.runtimeId, target.hex,
    ), isTrue);
    await _until(tester, () async => writes.injectedFailures == 1);
    _expectCheckpointPrerequisites(writes, 1);
    expect(writes.bossWrites, 1);
    expect(writes.bossCommits, 0);
    var campaign = await const SuroyPersistenceRepository().loadCampaign();
    expect(const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign.value!), _holdPhase);
    expect(_hud(tester).objectiveTitle, 'Hold the Ground');
    expect((await const SuroyBook1EndgameRuntimeStateRepository().loadForPhase(_holdPhase.name))!
        .pveRuntime!.enemies[target.runtimeId]!.isDefeated, isTrue);
    writes.failBossWrite = false;
    _hud(tester).onPass!();
    await _until(tester, () async {
      final stored = await const SuroyPersistenceRepository().loadCampaign();
      return writes.bossCommits == 1 &&
          const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(stored.value!) == _bossPhase;
    });
    expect(writes.bossWrites, 2);
    expect(writes.injectedFailures, 1);
    _expectCheckpointPrerequisites(writes, 2);
    campaign = await const SuroyPersistenceRepository().loadCampaign();
    expect(const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign.value!), _bossPhase);
    expect((await _bossSnapshot())!.pveRuntime!.book1Bosses, hasLength(1));
    await _close(tester);
  });

  for (final malformed in <bool>[false, true]) {
    testWidgets('missing/corrupt boss snapshot blocks play without fresh boss reset: $malformed', (tester) async {
      _size(tester);
      final fixture = await _seed(bossPhase: true);
      final prefs = await SharedPreferences.getInstance();
      final key = SuroyBook1EndgameEncounterRepository.storageKeyForPhase(_bossPhase.name);
      if (malformed) { await prefs.setString(key, 'broken-json'); }
      else { await prefs.remove(key); }
      await _open(tester);
      expect(_hud(tester).objectiveState, 'RESUME UNAVAILABLE');
      expect(_court(tester).controls.canMoveBeing!(fixture.attackerId), isFalse);
      expect(_court(tester).controls.canAttackBeing!(fixture.attackerId), isFalse);
      final round = _hud(tester).round;
      _hud(tester).onPass!();
      await tester.pump(const Duration(milliseconds: 200));
      expect(_hud(tester).round, round);
      expect(prefs.getString(key), malformed ? 'broken-json' : null);
      await _close(tester);
    });
  }

  testWidgets('existing authored and canonical Tiyanak QA share the boss turn and stay ephemeral', (tester) async {
    _size(tester);
    final results = <Object>[];
    for (final canonical in <bool>[false, true]) {
      SharedPreferences.setMockInitialValues(<String, Object>{'player-sentinel': 'unchanged'});
      final traces = <Map<String, dynamic>>[];
      await tester.pumpWidget(MaterialApp(home: SuroyAdventureHexMapScreen(
        mapId: 'davao', storyFacing: true, partyRepository: _NoQaPartyStorage(),
        qaPreset: canonical ? SuroyEndgameQaPreset.canonicalPhase : SuroyEndgameQaPreset.davaoTiyanakReveal,
        qaCanonicalPhase: canonical ? _bossPhase : null,
        bossSpawnRandom: math.Random(50),
        qaTraceSink: (value) => traces.add(jsonDecode(value) as Map<String, dynamic>),
      )));
      await tester.pump(const Duration(milliseconds: 200));
      await finishK32TiyanakIntroduction(tester);
      expect(_hud(tester).objectiveTitle, 'Tiyanak');
      final initial = SuroyBook1EndgameRuntimeStateCodec.pveRuntimeFromJson(
        (traces.last['runtime'] as Map)['pveRuntime'],
      );
      expect(initial.book1Bosses[_bossId]!.hex, 1);
      expect(initial.enemies, hasLength(3));
      expect(initial.enemies.values.every((e)=>e.waveId=='book1.tiyanak.opening.$_bossId'),isTrue);
      _hud(tester).onPass!();
      await tester.pump(const Duration(milliseconds: 200));
      final runtime = traces.last['runtime'] as Map;
      final moved = SuroyBook1EndgameRuntimeStateCodec.pveRuntimeFromJson(runtime['pveRuntime']);
      final reachedBoss = moved.book1Bosses[_bossId]!;
      expect(reachedBoss.runtimeId, initial.book1Bosses[_bossId]!.runtimeId);
      expect(reachedBoss.boss, initial.book1Bosses[_bossId]!.boss);
      expect(reachedBoss.hp, initial.book1Bosses[_bossId]!.hp);
      expect(reachedBoss.isActive, isTrue);
      final usedBakho = SuroyBook1EndgameRuntimeStateCodec.book1BossSkillFromJson(runtime['book1BossSkill'])
          .tiyanakBakhoUsedBossIds.contains(_bossId);
      expect(moved.enemies.values.where((e)=>e.waveId=='book1.tiyanak.opening.$_bossId'),hasLength(3));
      expect(moved.enemies.values.where((e)=>e.waveId=='book1.tiyanak.bakho.$_bossId'),hasLength(usedBakho ? 3 : 0));
      expect(moved.enemies,hasLength(usedBakho ? 6 : 3));
      expect(moved.waves,hasLength(usedBakho ? 2 : 1));
      expect(moved.activeEnemies.map((e)=>e.hex).toSet().length,moved.activeEnemies.length);
      expect(moved.activeEnemies.any((e)=>e.hex==reachedBoss.hex),isFalse);
      expect(_hud(tester).round, 2);
      results.add(runtime['pveRuntime'] as Object);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys(), <String>{'player-sentinel'});
      expect(prefs.getString('player-sentinel'), 'unchanged');
      await _close(tester);
    }
    expect(results[1], results[0]);
  });
}
