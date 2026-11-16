import 'dart:math';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_court_3x10_foundation.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manananggal_scene_progress.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_state.dart';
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
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_biringan_profile.dart';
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
import 'package:pisonet_adventures/features/suroy/tray/data/suroy_tray_repository.dart';
import 'package:pisonet_adventures/features/suroy/tray/domain/suroy_tray_snapshot.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_chapter_route.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_story_gaba_spawn_runtime.dart';

import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_biringan_manananggal_progression.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';

const _bossPhase = SuroyBook1EndgamePhase.ch16BiringanManananggalBoss;
const _holdPhase = SuroyBook1EndgamePhase.ch16BiringanHoldGround;
const _bossId = SuroyBook1BiringanManananggalProgression.runtimeId;
const _tray = SuroyTraySnapshot(coinQuantities: <String, int>{
  'being:aswang': 1, 'being:duwende': 1, 'being:tikbalang': 1, 'being:kapre': 1,
});
const _consumed = <String>{'ch16.teleport.siquijor_to_davao', 'ch16.teleport.davao_to_biringan'};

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
      final party = await const SuroyPlayerPartyRepository().loadForMap('biringan');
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

Future<({String attackerId, String targetId})> _seed({bool bossPhase = false, bool splitBoss = false}) async {
  var party = const SuroyBook1EndgameAuthoredParty().ensureBiringanOpening(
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
      .begin(SuroyBook1EndgameBiringanProfile.objective);
  String targetId = '';
  for (var sequence = 1; sequence <= 3; sequence++) {
    final step = const SuroyStoryObjectiveRuntimeController().completeHoldCombatRound(
      definition: SuroyBook1EndgameBiringanProfile.objective, state: objective,
      completedCombatRound: sequence, currentHex: 15,
    );
    final emitted = const SuroyObjectivePressureEngine().resolve(
      profile: SuroyBook1EndgameBiringanProfile.pressure, state: pressure,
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
      state: pve, boss: SuroyBook1EndgameBoss.manananggal, hex: 28, maxHp: 45,
    );
    if (splitBoss) {
      pve = const SuroyBook1BiringanManananggalProgression().spawn(
        random: _FixedSpawnRandom(),
        pve: SuroyPveRuntimeState(enemies: pve.enemies, waves: pve.waves,
          completedWaveIds: pve.completedWaveIds, nextRuntimeOrdinal: pve.nextRuntimeOrdinal),
        party: party);
    }
    targetId = _bossId;
  }
  final campaign = const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
    campaign: const SuroyCampaignState(
      campaignId: 'suroy_story', currentChapterId: 'chapter_16',
      currentStoryNodeId: 'stale_projection_input',
      storyFlags: <String>{SuroyBook1EndgameBiringanProfile.completeFlag},
    ), phase: phase,
  );
  SharedPreferences.setMockInitialValues(<String, Object>{
    SuroyPersistenceKeys.campaign: const SuroyPersistenceCodec().encodeCampaign(campaign),
    SuroyTrayRepository.storageKey: jsonEncode(_tray.toJson()),
    '${SuroyPlayerPartyRepository.storagePrefix}biringan': jsonEncode(
      SuroyPlayerPartySnapshot(mapId: 'biringan', traySignature: _tray.signature, party: party).toJson(),
    ),
    SuroyBook1ExplorationState.persistenceNamespace: const SuroyExplorationCodec().encode(
      SuroyBook1ExplorationState(maps: <String, SuroyMapExplorationState>{
        'biringan': SuroyMapExplorationState(mapId: 'biringan', currentHex: 15,
          discoveredHexes: List<int>.generate(30, (i) => i).toSet()),
      }),
    ),
  });
  expect(await const SuroyBook1EndgameRuntimeStateRepository().saveRuntime(
    canonicalPhaseId: phase.name, mapId: 'biringan', traySignature: _tray.signature,
    objective: objective, pressure: pressure, pveRuntime: pve,
    combatTurn: const SuroyPveTurnState(round: 4), pveStatus: const SuroyPveStatusState(),
    book1BossSkill: const SuroyBook1BossSkillState(), aswangSkill: const SuroyAswangSkillState(),
    tikbalangSkill: const SuroyTikbalangSkillState(), kapreSkill: const SuroyKapreSkillState(),
    playerManananggalSkill: const SuroyManananggalSkillState(), sirenaSkill: const SuroySirenaSkillState(),
    duwendeSkill: const SuroyDuwendeSkillState(),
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

Future<void> _open(WidgetTester tester, {SuroyPersistenceRepository? repository, String expectedMap = 'biringan'}) async {
  final campaign = await const SuroyPersistenceRepository().loadCampaign();
  final route = const SuroyChapterRouteRegistry().resolve(campaign.value);
  expect(route.destinationId, expectedMap);
  await tester.pumpWidget(MaterialApp(home: SuroyAdventureHexMapScreen(
    mapId: route.destinationId, storyFacing: true,
    bossSpawnRandom: _FixedSpawnRandom(),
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

Future<void> _finishManananggalIntro(WidgetTester tester) async {
  // A fresh entry first completes its 450ms zoom, 1000ms pan and 250ms still beat.
  for (var i = 0; i < 45; i++) {
    final gate = find.byKey(const Key('k38_manananggal_pan_input'));
    if (gate.evaluate().isEmpty || !tester.widget<AbsorbPointer>(gate).absorbing) break;
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pump(const Duration(milliseconds: 350));
  for (var i=0;i<4;i++) {
    if (find.byKey(const Key('k37_intro')).evaluate().isEmpty) return;
    await tester.tap(find.byKey(const Key('k37_scene_continue')));
    for (var j=0;j<12;j++) { await tester.pump(const Duration(milliseconds:50)); }
  }
}

class _ReturnWrites extends SuroyPersistenceRepository {
  bool failReturn = false;
  bool failPanel = false;
  int returnAttempts = 0;
  final prerequisites = <({SuroyBook1EndgameDecodedRuntimeState? runtime, SuroyPlayerPartySnapshot? party})>[];
  @override
  Future<void> saveCampaign(SuroyCampaignState campaign) async {
    if (failPanel && campaign.storyFlags.contains('ch16.manananggal.introduction.v1.1')) {
      throw StateError('Injected panel failure');
    }
    if (campaign.activeCheckpointId == 'ch16.siquijor.return') {
      returnAttempts++;
      prerequisites.add((
        runtime: await const SuroyBook1EndgameRuntimeStateRepository().loadForPhase('ch16SiquijorReturn'),
        party: await const SuroyPlayerPartyRepository().loadForMap('siquijor')));
      if (failReturn) throw StateError('Injected return failure');
    }
    await super.saveCampaign(campaign);
  }
}

Future<void> _tickScene(WidgetTester tester) async {
  for(var j=0;j<25;j++) { await tester.pump(const Duration(milliseconds:50)); }
}

Future<void> _approachLower(WidgetTester tester, String attackerId, int lowerHex) async {
  const rules = SuroyDulaPveCombatRules();
  for (var step = 0; step < 10; step++) {
    final attacker = _court(tester).beings.singleWhere((b) => b.instanceId == attackerId);
    if (rules.hexDistance3x10(attacker.hex, lowerHex) <= 1) return;
    final occupied = _court(tester).beings.where((b) => b.hp > 0).map((b) => b.hex).toSet();
    final choices = SuroyCourt3x10Foundation.adjacentHexes(attacker.hex)
        .where((h) => h != lowerHex && !occupied.contains(h) &&
          rules.hexDistance3x10(h, lowerHex) < rules.hexDistance3x10(attacker.hex, lowerHex))
        .toList()..sort((a, b) => rules.hexDistance3x10(a, lowerHex)
          .compareTo(rules.hexDistance3x10(b, lowerHex)));
    expect(choices, isNotEmpty, reason: 'Reach the hidden body through live legal movement.');
    expect(await _court(tester).controls.onMoveRequested!(attackerId, choices.first), isTrue);
    await tester.pump(const Duration(milliseconds: 100));
  }
  fail('Could not approach lower body through live moves.');
}


class _FixedSpawnRandom implements Random {
  @override
  int nextInt(int max) => 2 % max;
  @override
  bool nextBool() => throw UnsupportedError('Only nextInt is used.');
  @override
  double nextDouble() => throw UnsupportedError('Only nextInt is used.');
}

void main() {
  testWidgets('K40 upper return and lower-only defeat survive normal Story reopen', (tester) async {
    _size(tester);
    final fixture = await _seed(bossPhase: true, splitBoss: true);
    await _open(tester);
    const lowerId = SuroyBook1BiringanManananggalProgression.lowerRuntimeId;
    final initial = (await _bossSnapshot())!;
    final lowerHex = initial.pveRuntime!.book1Bosses[lowerId]!.hex;
    expect(initial.pveRuntime!.book1Bosses[_bossId]!.hp, 90);
    expect(initial.pveRuntime!.book1Bosses[lowerId]!.hp, 45);
    expect(lowerHex, 2, reason: 'Injected choice selects displayed hex 11 through the production factory.');
    expect(_court(tester).beings.any((b) => b.instanceId == lowerId), isFalse);
    final aswangBefore = _court(tester).beings.singleWhere((b) => b.beingId == 'aswang' && b.ownerId == 'player_a');
    expect(await _court(tester).controls.onMoveRequested!(aswangBefore.instanceId, lowerHex), isFalse);
    expect((await _bossSnapshot())!.endgameActionsRemaining, 5);
    expect(_court(tester).beings.singleWhere((b) => b.instanceId == aswangBefore.instanceId).hex, aswangBefore.hex);
    for (var hit = 1; hit <= 5; hit++) {
      expect(await _court(tester).controls.onAttackRequested!(fixture.attackerId,
        'tikbalang_branch_throw', _bossId, 28), isTrue);
      await _until(tester, () async => (await _bossSnapshot())!.pveRuntime!
        .book1Bosses[_bossId]!.hp == (90 - hit * 20).clamp(0, 90));
    }
    expect(_hud(tester).feedbackMessage, 'NANAI: Something still lingers beyond our sight… Stay watchful.');
    expect((await _bossSnapshot())!.pveRuntime!.book1Bosses[_bossId]!.respawnRound, 5);
    // K53: hit five exhausts the turn. The existing respawn occurs on the
    // automatic round, without a manual Pass or premature boss defeat scene.
    await _until(tester, () async => (await _bossSnapshot())!.combatTurn!.round == 5);
    expect(find.byKey(const Key('k37_defeat')), findsNothing);
    expect(_hud(tester).objectiveState, 'DESTROY LOWER BODY');
    expect(_hud(tester).feedbackMessage, 'NANAI: It rises again… Something is keeping it here.');
    final prefs = await SharedPreferences.getInstance();
    final key = SuroyBook1EndgameEncounterRepository.storageKeyForPhase(_bossPhase.name);
    final pendingBytes = prefs.getString(key);
    await _close(tester); await _open(tester);
    expect(prefs.getString(key), pendingBytes, reason: 'Open must not rewrite reached state.');
    expect(find.byKey(const Key('k37_intro')), findsNothing);
    expect((await _bossSnapshot())!.combatTurn!.round, 5);
    final returned = (await _bossSnapshot())!;
    expect(returned.pveRuntime!.book1Bosses[_bossId]!.hp, 90);
    expect(returned.pveRuntime!.book1Bosses[_bossId]!.respawnRound, isNull);
    expect(returned.pveRuntime!.book1Bosses[lowerId]!.hex, lowerHex);
    expect(returned.pveRuntime!.book1Bosses[lowerId]!.hp, 45);
    expect(_hud(tester).feedbackMessage, isNot('NANAI: It rises again… Something is keeping it here.'));
    expect(returned.consumedOneShotIds, initial.consumedOneShotIds);
    await _close(tester); await _open(tester);
    final aswang = _court(tester).beings.singleWhere((b) => b.beingId == 'aswang' && b.ownerId == 'player_a');
    await _approachLower(tester, aswang.instanceId, lowerHex);
    expect(_court(tester).beings.any((b) => b.instanceId == lowerId), isTrue);
    final reachedBytes = prefs.getString(key);
    await _close(tester); await _open(tester);
    expect(prefs.getString(key), reachedBytes);
    expect((await _bossSnapshot())!.pveRuntime!.book1Bosses[lowerId]!.hex, lowerHex);
    expect(await _court(tester).controls.onMoveRequested!(aswang.instanceId, lowerHex), isFalse);
    for (var hit = 1; hit <= 2; hit++) {
      expect(await _court(tester).controls.onAttackRequested!(aswang.instanceId,
        'aswang_pounce', lowerId, lowerHex), isTrue);
      await _until(tester, () async => (await _bossSnapshot())!.pveRuntime!
        .book1Bosses[lowerId]!.hp == (45 - hit * 27).clamp(0, 45));
    }
    final defeated = (await _bossSnapshot())!;
    expect(defeated.pveRuntime!.activeBook1Bosses, isEmpty);
    expect(defeated.pveRuntime!.book1Bosses[_bossId]!.respawnRound, isNull);
    await tester.pump(const Duration(seconds: 2)); await _tickScene(tester);
    expect(find.byKey(const Key('k37_defeat')), findsOneWidget);
    expect(_hud(tester).objectiveState, 'DEFEATED');
    await _close(tester); await _open(tester); await _tickScene(tester);
    expect(find.byKey(const Key('k37_defeat')), findsOneWidget);
    expect((await _bossSnapshot())!.pveRuntime!.activeBook1Bosses, isEmpty);
    await _close(tester);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('clearing Biringan enters the authored boss and reopens without rewrite', (tester) async {
    _size(tester);
    final fixture = await _seed();
    final writes = _CampaignWrites();
    await _open(tester, repository: writes);
    final target = (await const SuroyBook1EndgameRuntimeStateRepository()
        .loadForPhase(_holdPhase.name))!.pveRuntime!.enemies[fixture.targetId]!;
    final partyBefore = await const SuroyPlayerPartyRepository().loadForMap('biringan');
    expect(await _court(tester).controls.onAttackRequested!(
      fixture.attackerId, 'tikbalang_branch_throw', target.runtimeId, target.hex,
    ), isTrue);
    await _until(tester, () async => writes.bossCommits == 1);
    _expectCheckpointPrerequisites(writes, 1);
    final saved = (await _bossSnapshot())!;
    final boss = saved.pveRuntime!.book1Bosses[_bossId]!;
    expect(boss.boss, SuroyBook1EndgameBoss.manananggal);
    expect(boss.hex, SuroyBook1EndgameBiringanProfile.hiddenBossHex);
    expect(boss.hp, 45 * 2);
    expect(saved.pveRuntime!.activeEnemies, isEmpty);
    expect(saved.pveRuntime!.enemies.containsKey(_bossId), isFalse);
    expect(saved.pressure!.emittedWaveIds, hasLength(3));
    expect(saved.combatTurn!.round, 4);
    expect(saved.endgameActionsRemaining, 4);
    expect(saved.consumedOneShotIds, _consumed);
    expect((await const SuroyPlayerPartyRepository().loadForMap('biringan'))!.toJson(), partyBefore!.toJson());
    expect(_hud(tester).objectiveTitle, 'Manananggal');
    final prefs = await SharedPreferences.getInstance();
    final key = SuroyBook1EndgameEncounterRepository.storageKeyForPhase(_bossPhase.name);
    final bytes = prefs.getString(key);
    await _close(tester);
    await _open(tester, repository: writes);
    expect(prefs.getString(key), bytes);
    expect(writes.bossCommits, 1);
    expect(_hud(tester).objectiveTitle, 'Manananggal');
    await _finishManananggalIntro(tester);
    _hud(tester).onPass!();
    await _until(tester, () async => (await _bossSnapshot())?.combatTurn?.round == 5);
    expect((await _bossSnapshot())!.pressure!.emittedWaveIds, saved.pressure!.emittedWaveIds);
    await _close(tester);
  });

  testWidgets('checkpoint failure retains cleared hold and retries without another round', (tester) async {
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
    expect(const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(
      (await const SuroyPersistenceRepository().loadCampaign()).value!), _holdPhase);
    expect(_hud(tester).objectiveTitle, 'Hold the Ground');
    final round = _hud(tester).round;
    writes.failBossWrite = false;
    _hud(tester).onPass!();
    await _until(tester, () async => writes.bossCommits == 1);
    expect(_hud(tester).round, round);
    expect((await _bossSnapshot())!.pveRuntime!.book1Bosses, hasLength(2));
    await _close(tester);
  });

  testWidgets('boss damage persists and pending defeat panels precede teleport', (tester) async {
    _size(tester);
    final fixture = await _seed(bossPhase: true);
    await _open(tester);
    for (var hit = 1; hit <= 3; hit++) {
      expect(await _court(tester).controls.onAttackRequested!(
        fixture.attackerId, 'tikbalang_branch_throw', _bossId, 28,
      ), isTrue);
      await _until(tester, () async => (await _bossSnapshot())?.pveRuntime?.book1Bosses[_bossId]?.hp ==
          (45 - hit * 20).clamp(0, 45));
      await _close(tester);
      await _open(tester);
      expect((await _bossSnapshot())!.pveRuntime!.book1Bosses[_bossId]!.hp, (45-hit*20).clamp(0,45));
    }
    expect(_hud(tester).objectiveState, 'DEFEATED');
    expect(const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(
      (await const SuroyPersistenceRepository().loadCampaign()).value!), _bossPhase);
    await _close(tester);
  });

  for (final corrupt in <bool>[false, true]) {
    testWidgets('missing/corrupt Manananggal snapshot blocks play: $corrupt', (tester) async {
      _size(tester);
      final fixture = await _seed(bossPhase: true);
      final prefs = await SharedPreferences.getInstance();
      final key = SuroyBook1EndgameEncounterRepository.storageKeyForPhase(_bossPhase.name);
      if (corrupt) { await prefs.setString(key, '{broken'); } else { await prefs.remove(key); }
      await _open(tester);
      expect(_hud(tester).objectiveState, 'RESUME UNAVAILABLE');
      expect(_court(tester).controls.canMoveBeing!(fixture.attackerId), isFalse);
      expect(await _court(tester).controls.onAttackRequested!(
        fixture.attackerId, 'tikbalang_branch_throw', _bossId, 28), isFalse);
      expect(await _bossSnapshot(), isNull);
      await _close(tester);
    });
  }

  testWidgets('legacy and canonical Manananggal QA reuse authored spawn without party storage', (tester) async {
    _size(tester);
    for (final canonical in <bool>[false, true]) {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final beforeKeys = prefs.getKeys();
      await tester.pumpWidget(MaterialApp(home: SuroyAdventureHexMapScreen(
        mapId: 'biringan', storyFacing: true,
        qaPreset: canonical ? SuroyEndgameQaPreset.canonicalPhase : SuroyEndgameQaPreset.biringanManananggalReveal,
        qaCanonicalPhase: canonical ? _bossPhase : null,
        bossSpawnRandom: _FixedSpawnRandom(), partyRepository: _NoQaPartyStorage(),
      )));
      for (var i=0;i<20;i++) { await tester.pump(const Duration(milliseconds:50)); }
      expect(_hud(tester).objectiveTitle, 'Manananggal');
      await _finishManananggalIntro(tester);
      expect(prefs.getKeys(), beforeKeys);
      _hud(tester).onPass!();
      for (var i=0;i<20;i++) { await tester.pump(const Duration(milliseconds:50)); }
      expect(prefs.getKeys(), beforeKeys);
      expect(tester.takeException(), isNull);
      await _close(tester);
    }
  });

  testWidgets('K37 pending introduction saves, retries and resumes without encounter rewrite', (tester) async {
    _size(tester);
    final fixture=await _seed(bossPhase:true);
    final campaign=(await const SuroyPersistenceRepository().loadCampaign()).value!;
    await const SuroyPersistenceRepository().saveCampaign(
      const SuroyManananggalSceneProgress(introduction:true).stamp(campaign));
    final writes=_ReturnWrites()..failPanel=true;
    await _open(tester,repository:writes); await _tickScene(tester);
    final before=(await _bossSnapshot())!;
    expect(find.byKey(const Key('k37_intro')), findsOneWidget);
    expect(_court(tester).introductionPanRequest, 0, reason: 'Resume must skip fresh-entry pan.');
    expect(_court(tester).controls.canMoveBeing!(fixture.attackerId),isFalse);
    _hud(tester).onPass!(); await _tickScene(tester);
    expect((await _bossSnapshot())!.combatTurn!.round,before.combatTurn!.round);
    await tester.tap(find.byKey(const Key('k37_scene_continue'))); await _tickScene(tester);
    expect(find.byKey(const Key('k37_save_error')), findsOneWidget);
    expect(find.text('1 / 4'),findsOneWidget);
    writes.failPanel=false;
    await tester.tap(find.byKey(const Key('k37_scene_continue'))); await _tickScene(tester);
    await _close(tester); await _open(tester,repository:writes); await _tickScene(tester);
    expect(find.text('2 / 4'),findsOneWidget);
    await _finishManananggalIntro(tester);
    expect(find.byKey(const Key('k37_intro')),findsNothing);
    final after=(await _bossSnapshot())!;
    expect(after.combatTurn!.round,before.combatTurn!.round);
    expect(after.endgameActionsRemaining,before.endgameActionsRemaining);
    expect(after.pveRuntime!.book1Bosses[_bossId]!.hp,before.pveRuntime!.book1Bosses[_bossId]!.hp);
    await _close(tester);await _open(tester,repository:writes);await _tickScene(tester);
    expect(find.byKey(const Key('k37_intro')),findsNothing);
    await _close(tester);
  });

  testWidgets('K37 live defeat panels retry destination and resume Siquijor without replay', (tester) async {
    _size(tester);
    final fixture=await _seed(bossPhase:true);
    final writes=_ReturnWrites()..failReturn=true;
    await _open(tester,repository:writes);
    final partyBefore=(await const SuroyPlayerPartyRepository().loadForMap('biringan'))!;
    for(var i=1;i<=3;i++) {
      expect(await _court(tester).controls.onAttackRequested!(fixture.attackerId,
        'tikbalang_branch_throw',_bossId,28),isTrue);
      await _until(tester,() async => (await _bossSnapshot())!.pveRuntime!.book1Bosses[_bossId]!.hp==(45-i*20).clamp(0,45));
    }
    await tester.pump(const Duration(seconds:2)); await _tickScene(tester);
    expect(find.byKey(const Key('k37_defeat')),findsOneWidget);
    await tester.tap(find.byKey(const Key('k37_scene_continue')));await _tickScene(tester);
    await _close(tester);await _open(tester,repository:writes);await _tickScene(tester);
    expect(find.text('2 / 4'),findsOneWidget);
    for(var i=0;i<3;i++) {
      await tester.tap(find.byKey(const Key('k37_scene_continue')));await _tickScene(tester);
    }
    expect(writes.returnAttempts,1);
    expect((await const SuroyPersistenceRepository().loadCampaign()).value!.activeCheckpointId,'ch16.biringan.manananggal_boss');
    expect(writes.prerequisites.single.runtime, isNotNull);
    expect(writes.prerequisites.single.party, isNotNull);
    final reachedRound=(await _bossSnapshot())!.combatTurn!.round;
    writes.failReturn=false;
    _hud(tester).onPass!();
    for(var i=0;i<80;i++) {
      await tester.pump(const Duration(milliseconds:50));
      if(find.byType(SuroyAdventureHexMapScreen).evaluate().length==1 &&
         tester.widget<SuroyAdventureHexMapScreen>(find.byType(SuroyAdventureHexMapScreen)).mapId=='siquijor' &&
         find.byType(SuroyPixelCourt).evaluate().isNotEmpty) break;
    }
    await _tickScene(tester);
    expect(writes.returnAttempts,2);
    expect((await _bossSnapshot())!.combatTurn!.round,reachedRound);
    expect(tester.widget<SuroyAdventureHexMapScreen>(find.byType(SuroyAdventureHexMapScreen)).mapId,'siquijor');
    final party=(await const SuroyPlayerPartyRepository().loadForMap('siquijor'))!;
    for(final b in partyBefore.party.beings.values) {
      expect(party.party.beings[b.runtimeId]!.hp,b.hp);
      expect(party.party.beings[b.runtimeId]!.status,b.status);
    }
    final snapshot=(await const SuroyBook1EndgameRuntimeStateRepository().loadForPhase('ch16SiquijorReturn'))!;
    expect(snapshot.objective,isNull);expect(snapshot.pveRuntime!.activeEnemies,isEmpty);
    expect(snapshot.pveRuntime!.book1Bosses,isEmpty);
    expect(snapshot.consumedOneShotIds,contains('ch16.teleport.biringan_to_siquijor'));
    expect(_hud(tester).objectiveTitle,'Hold the Ground');
    expect((await const SuroyPersistenceRepository().loadCampaign()).value!.activeCheckpointId, 'ch17.siquijor.hold_ground');
    final prefs=await SharedPreferences.getInstance();
    final key=SuroyBook1EndgameEncounterRepository.storageKeyForPhase('ch17SiquijorHoldGround');
    final bytes=prefs.getString(key);
    await _close(tester);await _open(tester,repository:writes,expectedMap:'siquijor');await _tickScene(tester);
    expect(find.byKey(const Key('k37_defeat')),findsNothing);
    expect(find.byKey(const Key('k37_intro')),findsNothing);
    expect(prefs.getString(key),bytes);expect(writes.returnAttempts,2);
    expect(_court(tester).controls.canMoveBeing!(fixture.attackerId),isTrue);
    _hud(tester).onPass!();await _tickScene(tester);
    expect(prefs.getString(key),isNot(bytes));
    expect((await const SuroyBook1EndgameRuntimeStateRepository().loadForPhase('ch17SiquijorHoldGround'))!.objective!.heldRounds, 1);
    await _close(tester);
    await prefs.remove(key);
    await _open(tester,expectedMap:'siquijor');await _tickScene(tester);
    expect(_hud(tester).objectiveState,'RESUME UNAVAILABLE');
    expect(await const SuroyBook1EndgameRuntimeStateRepository().loadForPhase('ch17SiquijorHoldGround'),isNull);
    await _close(tester);
  }, timeout: const Timeout(Duration(minutes:2)));

  testWidgets('K37 canonical and legacy QA finish the same scenes and return without storage', (tester) async {
    _size(tester);
    for (final canonical in [false,true]) {
      SharedPreferences.setMockInitialValues(<String,Object>{'sentinel':'keep'});
      final prefs=await SharedPreferences.getInstance();
      await tester.pumpWidget(MaterialApp(home:SuroyAdventureHexMapScreen(
        mapId:'biringan',storyFacing:true,
        qaPreset:canonical ? SuroyEndgameQaPreset.canonicalPhase : SuroyEndgameQaPreset.biringanManananggalReveal,
        qaCanonicalPhase:canonical ? _bossPhase : null,
        bossSpawnRandom: _FixedSpawnRandom(), partyRepository:_NoQaPartyStorage())));
      await _tickScene(tester);await _finishManananggalIntro(tester);
      final aswang=_court(tester).beings.singleWhere((b)=>b.beingId=='aswang' && b.ownerId=='player_a');
      expect(_court(tester).beings.any((b)=>b.instanceId==SuroyBook1BiringanManananggalProgression.lowerRuntimeId), isFalse);
      await _approachLower(tester, aswang.instanceId, 2);
      final lower=_court(tester).beings.singleWhere((b)=>b.instanceId==SuroyBook1BiringanManananggalProgression.lowerRuntimeId);
      expect(lower.hex, 2);
      for(var hit=0;hit<2;hit++) {
        expect(await _court(tester).controls.onAttackRequested!(aswang.instanceId,
          'aswang_pounce',lower.instanceId,lower.hex),isTrue);
        await tester.pump(const Duration(milliseconds:100));
      }
      await tester.pump(const Duration(seconds:2));await _tickScene(tester);
      expect(find.byKey(const Key('k37_defeat')),findsOneWidget);
      for(var panel=0;panel<4;panel++) {
        await tester.tap(find.byKey(const Key('k37_scene_continue')));await _tickScene(tester);
      }
      await _tickScene(tester);
      expect(tester.widget<SuroyAdventureHexMapScreen>(find.byType(SuroyAdventureHexMapScreen)).mapId,'siquijor');
      expect(_hud(tester).objectiveTitle,'Hold the Ground');
      expect(prefs.getKeys(),{'sentinel'});expect(prefs.getString('sentinel'),'keep');
      await _close(tester);
    }
  });
}
