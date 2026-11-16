import 'support/suroy_k52_opening_driver.dart';
import 'dart:math' as math;
import 'support/suroy_k32_introduction_driver.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_tiyanak_defeat_impact.dart';
import 'support/suroy_k30_cinematic_driver.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_tiyanak_defeat_progress.dart';
import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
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
const _tray = SuroyTraySnapshot(coinQuantities: <String, int>{
  'being:aswang': 1, 'being:duwende': 1, 'being:tikbalang': 1, 'being:kapre': 1,
});
const _consumed = <String>{'ch16.teleport.siquijor_to_davao'};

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
  party = SuroyPlayerPartyState(nextOrdinal: party.nextOrdinal, beings: <String,SuroyPlayerBeing>{
    for (final entry in party.beings.entries)
      entry.key: entry.value.copyWith(hp: entry.value.hp - 5),
  });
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

Future<void> _open(WidgetTester tester, {SuroyPersistenceRepository? repository, SuroyPlayerPartyRepository? partyRepository, String expectedMap = 'davao'}) async {
  final campaign = await const SuroyPersistenceRepository().loadCampaign();
  final route = const SuroyChapterRouteRegistry().resolve(campaign.value);
  expect(route.destinationId, expectedMap);
  await tester.pumpWidget(MaterialApp(home: SuroyAdventureHexMapScreen(
    mapId: route.destinationId, storyFacing: true,
    campaignRepository: repository ?? const SuroyPersistenceRepository(),
    partyRepository: partyRepository ?? const SuroyPlayerPartyRepository(),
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


const _arrivalPhase = SuroyBook1EndgamePhase.ch16BiringanArrival;
const _arrivalOneShot = 'ch16.teleport.davao_to_biringan';
Future<SuroyBook1EndgameDecodedRuntimeState?> _arrivalSnapshot() =>
    const SuroyBook1EndgameRuntimeStateRepository().loadForPhase(_arrivalPhase.name);

class _TransitionWrites extends SuroyPersistenceRepository {
  bool failArrival = false;
  int failures = 0;
  int commits = 0;
  final prerequisites = <({SuroyPlayerPartySnapshot? party, SuroyBook1EndgameDecodedRuntimeState? runtime})>[];
  @override
  Future<void> saveCampaign(SuroyCampaignState campaign) async {
    if (campaign.activeCheckpointId == 'ch16.biringan.arrival') {
      prerequisites.add((
        party: await const SuroyPlayerPartyRepository().loadForMap('biringan'),
        runtime: await _arrivalSnapshot(),
      ));
      if (failArrival) { failures++; throw StateError('Injected arrival checkpoint failure'); }
      await super.saveCampaign(campaign);
      commits++;
      return;
    }
    await super.saveCampaign(campaign);
  }
}

Future<void> _defeatBoss(WidgetTester tester, String attacker) async {
  for (var hit = 0; hit < 2; hit++) {
    final boss = (await _bossSnapshot())!.pveRuntime!.book1Bosses[_bossId]!;
    expect(await _court(tester).controls.onAttackRequested!(
      attacker, 'tikbalang_branch_throw', _bossId, boss.hex), isTrue);
    await tester.pump(const Duration(milliseconds: 50));
  }
  await finishK30TiyanakScene(tester);
}
Future<void> _waitBiringan(WidgetTester tester) async {
  for (var i = 0; i < 100; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    final screens = tester.widgetList<SuroyAdventureHexMapScreen>(find.byType(SuroyAdventureHexMapScreen));
    if (screens.length == 1 && screens.single.mapId == 'biringan' &&
        find.byType(SuroyPixelCourt).evaluate().length == 1) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      return;
    }
  }
  fail('Biringan Court did not open after the completed Tiyanak defeat.');
}

void main() {
  testWidgets('K31 live defeat shakes and settles before panel one without extra runtime writes', (tester) async {
    _size(tester);
    final fixture = await _seed(bossPhase: true);
    await _open(tester);
    for (var hit = 0; hit < 2; hit++) {
      final boss = (await _bossSnapshot())!.pveRuntime!.book1Bosses[_bossId]!;
      expect(await _court(tester).controls.onAttackRequested!(
        fixture.attackerId, 'tikbalang_branch_throw', _bossId, boss.hex), isTrue);
      await tester.pump(const Duration(milliseconds: 50));
    }
    final prefs = await SharedPreferences.getInstance();
    final runtimeKey = SuroyBook1EndgameEncounterRepository.storageKeyForPhase(_bossPhase.name);
    final partyKey = '${SuroyPlayerPartyRepository.storagePrefix}davao';
    final runtimeBytes = prefs.getString(runtimeKey);
    final partyBytes = prefs.getString(partyKey);
    expect(tester.widget<SuroyTiyanakDefeatImpact>(find.byType(SuroyTiyanakDefeatImpact)).active, isFalse);
    for (var frame = 0; frame < 60; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (tester.widget<SuroyTiyanakDefeatImpact>(find.byType(SuroyTiyanakDefeatImpact)).active) break;
    }
    expect(tester.widget<SuroyTiyanakDefeatImpact>(find.byType(SuroyTiyanakDefeatImpact)).active, isTrue);
    expect(find.byKey(const Key('k30_tiyanak_cinematic')), findsNothing);
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 60));
    final matrix = tester.widget<Transform>(find.byKey(const Key('k31_tiyanak_shake_offset'))).transform;
    expect(matrix.storage[12].abs() + matrix.storage[13].abs(), greaterThan(.1));
    expect(find.byKey(const Key('k30_tiyanak_cinematic')), findsNothing);
    expect(prefs.getString(runtimeKey), runtimeBytes);
    expect(prefs.getString(partyKey), partyBytes);
    for (var frame = 0; frame < 40 &&
        find.byKey(const Key('k30_panel_0')).evaluate().isEmpty; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byKey(const Key('k30_panel_0')), findsOneWidget);
    final impact = tester.widget<SuroyTiyanakDefeatImpact>(find.byType(SuroyTiyanakDefeatImpact, skipOffstage: false));
    expect(impact.active, isFalse);
    expect(prefs.getString(runtimeKey), runtimeBytes);
    expect(prefs.getString(partyKey), partyBytes);
    expect((await const SuroyPersistenceRepository().loadCampaign()).value!.activeCheckpointId,
      'ch16.davao.tiyanak_boss');
    await tester.tap(find.byKey(const Key('k30_scene_continue')));
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await _close(tester);
    await tester.pumpWidget(MaterialApp(home: SuroyAdventureHexMapScreen(mapId: 'davao', storyFacing: true)));
    for (var frame = 0; frame < 60 &&
        find.byKey(const Key('k30_panel_1')).evaluate().isEmpty; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
      final effects = tester.widgetList<SuroyTiyanakDefeatImpact>(
        find.byType(SuroyTiyanakDefeatImpact, skipOffstage: false));
      expect(effects.any((effect) => effect.active), isFalse);
    }
    expect(find.byKey(const Key('k30_panel_1')), findsOneWidget);
    expect(prefs.getString(runtimeKey), runtimeBytes);
    expect(prefs.getString(partyKey), partyBytes);
    await _close(tester);
  });

  testWidgets('K30 mid-scene Continue resumes the next unread panel without encounter writes', (tester) async {
    _size(tester);
    final fixture = await _seed(bossPhase: true);
    await _open(tester);
    for (var hit = 0; hit < 2; hit++) {
      final boss = (await _bossSnapshot())!.pveRuntime!.book1Bosses[_bossId]!;
      expect(await _court(tester).controls.onAttackRequested!(
        fixture.attackerId, 'tikbalang_branch_throw', _bossId, boss.hex), isTrue);
      await tester.pump(const Duration(milliseconds: 50));
    }
    for (var frame = 0; frame < 100 &&
        find.byKey(const Key('k30_panel_0')).evaluate().isEmpty; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byKey(const Key('k30_panel_0')), findsOneWidget);
    expect((await const SuroyPersistenceRepository().loadCampaign()).value!.activeCheckpointId,
      'ch16.davao.tiyanak_boss');
    expect(await _arrivalSnapshot(), isNull);
    final prefs = await SharedPreferences.getInstance();
    final runtimeKey = SuroyBook1EndgameEncounterRepository.storageKeyForPhase(_bossPhase.name);
    final runtimeBytes = prefs.getString(runtimeKey);
    final partyKey = '${SuroyPlayerPartyRepository.storagePrefix}davao';
    final partyBytes = prefs.getString(partyKey);
    await tester.tap(find.byKey(const Key('k30_scene_continue')));
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byKey(const Key('k30_panel_1')), findsOneWidget);
    final saved = (await const SuroyPersistenceRepository().loadCampaign()).value!;
    expect(SuroyTiyanakDefeatProgress.read(saved).panel, 1);
    expect(saved.activeCheckpointId, 'ch16.davao.tiyanak_boss');
    expect(prefs.getString(runtimeKey), runtimeBytes);
    expect(prefs.getString(partyKey), partyBytes);
    await _close(tester);
    await tester.pumpWidget(MaterialApp(home: SuroyAdventureHexMapScreen(
      mapId: 'davao', storyFacing: true)));
    for (var frame = 0; frame < 60; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byKey(const Key('k30_panel_0')), findsNothing);
    expect(find.byKey(const Key('k30_panel_1')), findsOneWidget);
    expect(prefs.getString(runtimeKey), runtimeBytes);
    expect(prefs.getString(partyKey), partyBytes);
    for (var panel = 1; panel < 4; panel++) {
      expect(tester.widget<Text>(find.byKey(const Key('k30_panel_counter'))).data, '${panel + 1} / 4');
      await tester.tap(find.byKey(const Key('k30_scene_continue')));
      for (var frame = 0; frame < 12; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }
    await _waitBiringan(tester);
    expect(SuroyTiyanakDefeatProgress.read(
      (await const SuroyPersistenceRepository().loadCampaign()).value!).complete, isTrue);
    await _close(tester);
    await _open(tester, expectedMap: 'biringan');
    expect(find.byKey(const Key('k30_tiyanak_cinematic')), findsNothing);
    await _close(tester);
  });

  testWidgets('lethal attack opens Biringan automatically, preserves party and resumes reached wave and Duwende state', (tester) async {
    _size(tester);
    final fixture = await _seed(bossPhase: true);
    final writes = _TransitionWrites();
    await _open(tester, repository: writes);
    final before = (await const SuroyPlayerPartyRepository().loadForMap('davao'))!;
    await _defeatBoss(tester, fixture.attackerId);
    expect(writes.commits, 1);
    expect(writes.prerequisites, hasLength(1));
    expect(writes.prerequisites.single.party, isNotNull);
    expect(writes.prerequisites.single.runtime!.consumedOneShotIds, contains(_arrivalOneShot));
    await _waitBiringan(tester);
    expect(_hud(tester).objectiveTitle, 'Hold the Ground');
    expect(_hud(tester).actionsRemaining, 5);
    expect(_hud(tester).feedbackMessage, contains('surroundings have shifted'));
    final arrivedParty = (await const SuroyPlayerPartyRepository().loadForMap('biringan'))!;
    for (final entry in before.party.beings.entries) {
      final actual = arrivedParty.party.beings[entry.key]!;
      expect(actual.runtimeId, entry.value.runtimeId);
      expect(actual.hp, entry.value.hp);
      expect(actual.status, entry.value.status);
    }
    expect((await _arrivalSnapshot())!.pveRuntime!.book1Bosses, isEmpty);
    expect((await _arrivalSnapshot())!.objective!.heldRounds, 0);
    // Use the live skill owner, save, and reopen before its one-round shield expires.
    final duwende = arrivedParty.party.activeBeings.singleWhere((b) => b.kind == SuroyPlayerBeingKind.duwende);
    expect(await _court(tester).controls.onAttackRequested!(duwende.runtimeId, 'duwende_tabi_tabi_po', null, null), isTrue);
    await _until(tester, () async => (await _arrivalSnapshot())?.duwendeSkill?.tabiTabiLastUsedRoundByBeingId.isNotEmpty ?? false);
    final prefs = await SharedPreferences.getInstance();
    final key = SuroyBook1EndgameEncounterRepository.storageKeyForPhase(_arrivalPhase.name);
    final saved = prefs.getString(key);
    final partyKey = '${SuroyPlayerPartyRepository.storagePrefix}biringan';
    final savedParty = prefs.getString(partyKey);
    await _close(tester);
    await _open(tester, expectedMap: 'biringan', repository: writes);
    expect(prefs.getString(key), saved);
    expect(prefs.getString(partyKey), savedParty);
    expect(_hud(tester).feedbackMessage ?? '', isNot(contains('surroundings have shifted')));
    expect(await _court(tester).controls.onAttackRequested!(duwende.runtimeId, 'duwende_tabi_tabi_po', null, null), isFalse);
    expect(prefs.getString(key), saved, reason: 'Rejected cooldown cannot mutate encounter.');
    expect(await _court(tester).controls.onMoveRequested!(fixture.attackerId, 26), isTrue);
    await _until(tester, () async => (await const SuroyPlayerPartyRepository().loadForMap('biringan'))?.party.beings[fixture.attackerId]?.hex == 26);
    _hud(tester).onPass!();
    await _until(tester, () async => (await _arrivalSnapshot())?.pressure?.emittedWaveIds.length == 1);
    final wave = (await _arrivalSnapshot())!;
    expect(wave.combatTurn!.round, 2);
    expect(wave.objective!.heldRounds, 1);
    expect(wave.pveRuntime!.activeEnemies, hasLength(2));
    expect(wave.pveRuntime!.book1Bosses, isEmpty);
    expect(wave.duwendeSkill!.tabiTabiShieldByBeingId, isEmpty);
    final bytes = prefs.getString(key);
    await _close(tester);
    await _open(tester, expectedMap: 'biringan');
    expect(prefs.getString(key), bytes);
    expect((await _arrivalSnapshot())!.pressure!.emittedWaveIds, wave.pressure!.emittedWaveIds);
    expect((await _arrivalSnapshot())!.consumedOneShotIds, <String>{..._consumed, _arrivalOneShot});
    expect(writes.commits, 1);
    expect((await _bossSnapshot())!.pveRuntime!.book1Bosses[_bossId]!.isDefeated, isTrue);
    final evidenceDir = Platform.environment['SUROY_K1028_EVIDENCE_DIR'];
    if (evidenceDir != null && evidenceDir.isNotEmpty) {
      final campaign = (await const SuroyPersistenceRepository().loadCampaign()).value!;
      final reached = (await const SuroyBook1EndgameEncounterRepository().loadForPhase(_arrivalPhase.name))!;
      // Match K26's synchronous evidence write: real asynchronous file IO
      // cannot be awaited inside the widget test's fake-async zone.
      File('$evidenceDir${Platform.pathSeparator}K28_STORY_CONNECTION.json').writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert(<String,Object?>{
          'checkpoint': campaign.activeCheckpointId,
          'chapter': campaign.currentChapterId,
          'destinationCommits': writes.commits,
          'defeatSceneComplete': SuroyTiyanakDefeatProgress.read(campaign).complete,
          'defeatScenePanel': SuroyTiyanakDefeatProgress.read(campaign).panel,
          'party': (await const SuroyPlayerPartyRepository().loadForMap('biringan'))!.toJson(),
          'encounter': reached.toJson(),
          'sourceBossDefeated': (await _bossSnapshot())!.pveRuntime!.book1Bosses[_bossId]!.isDefeated,
          'screenReconstructionPassed': true,
          'physicalProcessDeathTested': false,
        }),
      );
    }
    await _close(tester);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('failed destination checkpoint preserves defeated Davao; Pass retries without another round', (tester) async {
    _size(tester);
    final fixture = await _seed(bossPhase: true);
    final writes = _TransitionWrites()..failArrival = true;
    await _open(tester, repository: writes);
    await _defeatBoss(tester, fixture.attackerId);
    expect(writes.failures, 1);
    expect(SuroyTiyanakDefeatProgress.read(
      (await const SuroyPersistenceRepository().loadCampaign()).value!).complete, isTrue);
    expect(find.byKey(const Key('k30_tiyanak_cinematic')), findsNothing);
    expect((await const SuroyPersistenceRepository().loadCampaign()).value!.activeCheckpointId, 'ch16.davao.tiyanak_boss');
    expect((await _bossSnapshot())!.pveRuntime!.book1Bosses[_bossId]!.isDefeated, isTrue);
    final round = (await _bossSnapshot())!.combatTurn!.round;
    final party = (await const SuroyPlayerPartyRepository().loadForMap('davao'))!.toJson();
    writes.failArrival = false;
    _hud(tester).onPass!();
    await _waitBiringan(tester);
    expect(writes.commits, 1);
    expect(writes.prerequisites, hasLength(2));
    expect((await _bossSnapshot())!.combatTurn!.round, round);
    expect((await const SuroyPlayerPartyRepository().loadForMap('davao'))!.toJson(), party);
    await _close(tester);
  });

  testWidgets('reopening saved Davao defeat retries the same automatic destination commit', (tester) async {
    _size(tester);
    final fixture = await _seed(bossPhase: true);
    final writes = _TransitionWrites()..failArrival = true;
    await _open(tester, repository: writes);
    await _defeatBoss(tester, fixture.attackerId);
    await _close(tester);
    writes.failArrival = false;
    // Continue resolves Davao first; its reached defeat completes the handoff.
    await tester.pumpWidget(MaterialApp(home: SuroyAdventureHexMapScreen(
      mapId: 'davao', storyFacing: true, campaignRepository: writes)));
    await _waitBiringan(tester);
    expect(writes.commits, 1);
    expect((await _bossSnapshot())!.pveRuntime!.book1Bosses[_bossId]!.hp, 0);
    await _close(tester);
  });

  for (final corrupt in <String>['missing-encounter','corrupt-encounter','missing-party','wrong-tray']) {
    testWidgets('Biringan $corrupt blocks resume without rebuilding or writing state', (tester) async {
      _size(tester);
      final fixture = await _seed(bossPhase: true);
      await _open(tester);
      await _defeatBoss(tester, fixture.attackerId);
      await _waitBiringan(tester);
      await _close(tester);
      final prefs = await SharedPreferences.getInstance();
      final key = SuroyBook1EndgameEncounterRepository.storageKeyForPhase(_arrivalPhase.name);
      if (corrupt == 'missing-encounter') await prefs.remove(key);
      if (corrupt == 'corrupt-encounter') await prefs.setString(key, 'broken-json');
      if (corrupt == 'missing-party') await prefs.remove('${SuroyPlayerPartyRepository.storagePrefix}biringan');
      if (corrupt == 'wrong-tray') await prefs.setString(SuroyTrayRepository.storageKey,
          jsonEncode(const SuroyTraySnapshot(coinQuantities: <String,int>{'being:aswang':1}).toJson()));
      final before = <String,Object?>{for(final k in prefs.getKeys()) k:prefs.get(k)};
      await _open(tester, expectedMap: 'biringan');
      expect(_hud(tester).objectiveState, 'RESUME UNAVAILABLE');
      expect(_court(tester).controls.canMoveBeing!(fixture.attackerId), isFalse);
      final round = _hud(tester).round;
      _hud(tester).onPass!();
      await tester.pump(const Duration(milliseconds: 200));
      expect(_hud(tester).round, round);
      expect(<String,Object?>{for(final k in prefs.getKeys()) k:prefs.get(k)}, before);
      await _close(tester);
    });
  }

  for (final canonical in <bool>[false, true]) {
    testWidgets('existing Tiyanak QA reaches same Biringan gameplay without storage: $canonical', (tester) async {
      _size(tester);
      SharedPreferences.setMockInitialValues(<String,Object>{'sentinel':'untouched'});
      final traces = <Map<String,dynamic>>[];
      await tester.pumpWidget(MaterialApp(home: SuroyAdventureHexMapScreen(
        mapId:'davao', storyFacing:true, partyRepository: _NoQaPartyStorage(),
        qaPreset: canonical ? SuroyEndgameQaPreset.canonicalPhase : SuroyEndgameQaPreset.davaoTiyanakReveal,
        qaCanonicalPhase: canonical ? _bossPhase : null,
        bossSpawnRandom: math.Random(50),
        qaTraceSink: (value) => traces.add(jsonDecode(value) as Map<String,dynamic>),
      )));
      await tester.pump(const Duration(milliseconds:200));
      await finishK32TiyanakIntroduction(tester);
      final initial = SuroyBook1EndgameRuntimeStateCodec.pveRuntimeFromJson(
        (traces.last['runtime'] as Map)['pveRuntime']);
      final tikbalang = _court(tester).beings.singleWhere(
        (b) => b.beingId == 'tikbalang' && !b.gabaManifestation);
      expect(initial.book1Bosses[_bossId]!.hex, 1);
      expect(initial.book1Bosses[_bossId]!.hp, 35);
      expect(tikbalang.hex, 20);
      // K28.2: the authored boss is six hexes away, not the nearby normal
      // Story fixture. A rejected distant shot cannot make it approach us.
      expect(SuroyHexRules.distance(tikbalang.hex, 1), greaterThan(2));
      expect(await _court(tester).controls.onAttackRequested!(
        tikbalang.instanceId, 'tikbalang_branch_throw', _bossId, 1), isFalse);
      await tester.pump(const Duration(milliseconds: 50));
      expect(_hud(tester).actionsRemaining, 5);
      // K52: entry companions occupy the old fixed approach. Use real legal
      // moves/attacks to clear both groups; preserve the original boss-hit checks.
      expect(initial.activeEnemies, hasLength(3));
      await clearK52CompanionsAndApproach(tester, tikbalang.instanceId, traces);
      var hits = 0;
      for (final expectedHp in <int>[15, 0]) {
        // Read the current Court, not the previous attack-request trace.
        final boss = _court(tester).beings.singleWhere(
          (b) => b.instanceId == _bossId);
        final attacker = _court(tester).beings.singleWhere(
          (b) => b.instanceId == tikbalang.instanceId);
        expect(SuroyHexRules.distance(attacker.hex, boss.hex), lessThanOrEqualTo(2));
        final accepted = await _court(tester).controls.onAttackRequested!(
          attacker.instanceId, 'tikbalang_branch_throw', _bossId, boss.hex);
        expect(accepted, isTrue, reason: _hud(tester).feedbackMessage);
        if (accepted) hits++;
        await tester.pump(const Duration(milliseconds: 100));
        // The trace is intentionally emitted before damage; verify that
        // contract, then assert reached HP through the rebuilt HUD/Court.
        expect(traces.last['event'], 'attackRequest');
        final requested = SuroyBook1EndgameRuntimeStateCodec.pveRuntimeFromJson(
          (traces.last['runtime'] as Map)['pveRuntime']);
        expect(requested.book1Bosses[_bossId]!.hp, boss.hp);
        expect(_hud(tester).objectiveTitle, 'Tiyanak');
        expect(_hud(tester).objectiveProgress, '$expectedHp/35 HP');
        expect(_hud(tester).objectiveState,
            expectedHp == 0 ? 'DEFEATED' : 'BOSS FIGHT');
        expect(_court(tester).defeatedGabaInstanceIds.contains(_bossId),
            expectedHp == 0);
        final visualId = expectedHp == 0 ? '$_bossId:defeat' : _bossId;
        expect(_court(tester).beings.singleWhere(
          (b) => b.instanceId == visualId).hp, expectedHp);
      }
      expect(hits, 2);
      await finishK30TiyanakScene(tester);
      await _waitBiringan(tester);
      expect(_hud(tester).objectiveTitle, 'Hold the Ground');
      expect(_hud(tester).actionsRemaining, 5);
      _hud(tester).onPass!();
      await tester.pump(const Duration(milliseconds:200));
      expect(_hud(tester).objectiveProgress, '1/3 ROUNDS');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys(), <String>{'sentinel'});
      expect(prefs.getString('sentinel'),'untouched');
      await _close(tester);
    });
  }
}
