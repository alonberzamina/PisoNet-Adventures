import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_court_3x10_foundation.dart';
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
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_engine.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_story_gaba_spawn_runtime.dart';

const _tray = SuroyTraySnapshot(coinQuantities: <String, int>{
  'being:aswang': 1,
  'being:duwende': 1,
  'being:kapre': 1,
  'being:tikbalang': 1,
});
const _rules = SuroyDulaPveCombatRules();
const _partyKey = '${SuroyPlayerPartyRepository.storagePrefix}davao';
const _consumed = <String>{'ch16.teleport.siquijor_to_davao'};
final _evidence = <String, Object?>{};

class _TrackedPartyRepository extends SuroyPlayerPartyRepository {
  int saves = 0;

  @override
  Future<bool> saveForMap({
    required String mapId,
    required String traySignature,
    required SuroyPlayerPartyState party,
  }) {
    saves++;
    return super.saveForMap(
      mapId: mapId, traySignature: traySignature, party: party,
    );
  }
}

// Seed a reached Wave 2 save using existing authored pressure and Story spawn
// owners. This is a test fixture, never a new QA route or gameplay engine.
Future<String> _seed(
  SuroyBook1EndgamePhase phase,
  SuroyPlayerBeingKind attackerKind,
) async {
  final campaign = const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
    campaign: const SuroyCampaignState(
      campaignId: 'suroy_story', currentChapterId: 'chapter_16',
      currentStoryNodeId: 'stale_projection_input',
    ),
    phase: phase,
  );
  var party = const SuroyPlayerPartyState(nextOrdinal: 9);
  for (final kind in <SuroyPlayerBeingKind>[
    SuroyPlayerBeingKind.aswang, SuroyPlayerBeingKind.tikbalang,
    SuroyPlayerBeingKind.kapre, SuroyPlayerBeingKind.duwende,
  ]) {
    final hex = kind == attackerKind ? 20
        : kind == SuroyPlayerBeingKind.kapre ? 15
        : kind == SuroyPlayerBeingKind.duwende ? 17 : 14;
    party = const SuroyPlayerPartyRuntime().manifest(
      state: party, kind: kind, hex: hex,
    );
  }
  final attacker = party.beings.values.singleWhere((b) => b.kind == attackerKind);
  party = const SuroyPlayerPartyRuntime().applyDamage(
    state: party, runtimeId: attacker.runtimeId, damage: 20,
  );
  // Story now stops when any trio member falls. Keep the trio alive so this
  // fixture continues to exercise movement, attacks and runtime round-trips.
  var pve = const SuroyPveRuntimeState();
  var pressure = const SuroyObjectivePressureState();
  var objective = const SuroyStoryObjectiveRuntimeController()
      .begin(SuroyBook1EndgameDavaoProfile.objective);
  for (var sequence = 1; sequence <= 2; sequence++) {
    final completed = const SuroyStoryObjectiveRuntimeController()
        .completeHoldCombatRound(
      definition: SuroyBook1EndgameDavaoProfile.objective,
      state: objective, completedCombatRound: sequence, currentHex: 15,
    );
    final emitted = const SuroyObjectivePressureEngine().resolve(
      profile: SuroyBook1EndgameDavaoProfile.pressure,
      state: pressure, trigger: completed.pressureTrigger!,
      progressSequence: completed.pressureSequence,
    );
    expect(emitted.directives, hasLength(1));
    final spawned = const SuroyStoryGabaSpawnRuntime().applyDirective(
      state: pve, directive: emitted.directives.single,
      spawnCandidates: sequence == 1 ? <int>[0, 2] : <int>[26, 28],
      seed: 0,
      reservedHexes: party.activeBeings.expand((b) => b.occupiedHexes).toSet(),
    );
    expect(spawned.spawned, hasLength(2));
    pve = spawned.state;
    if (sequence == 1) {
      for (final enemy in spawned.spawned) {
        pve = const SuroyPveRuntime().defeatEnemy(pve, enemy.runtimeId);
      }
    }
    pressure = emitted.state;
    objective = completed.state;
  }
  final target = pve.activeEnemies.singleWhere(
    (enemy) => enemy.being == SuroyGabaBeingKind.aswang,
  );
  expect(target.hex, 26);
  expect(target.modifiers, isEmpty);
  expect(target.hp, 10); // Existing Story manifestation policy, not raw PvE HP.
  SharedPreferences.setMockInitialValues(<String, Object>{
    SuroyPersistenceKeys.campaign:
        const SuroyPersistenceCodec().encodeCampaign(campaign),
    SuroyTrayRepository.storageKey: jsonEncode(_tray.toJson()),
    SuroyBook1ExplorationState.persistenceNamespace:
        const SuroyExplorationCodec().encode(SuroyBook1ExplorationState(
      maps: <String, SuroyMapExplorationState>{
        'davao': SuroyMapExplorationState(
          mapId: 'davao', currentHex: 15,
          discoveredHexes: Set<int>.from(List<int>.generate(30, (i) => i)),
        ),
      },
    )),
    _partyKey: jsonEncode(SuroyPlayerPartySnapshot(
      mapId: 'davao', traySignature: _tray.signature, party: party,
    ).toJson()),
  });
  expect(await const SuroyBook1EndgameRuntimeStateRepository().saveRuntime(
    canonicalPhaseId: phase.name, mapId: 'davao', traySignature: _tray.signature,
    objective: objective, pressure: pressure, pveRuntime: pve,
    combatTurn: const SuroyPveTurnState(round: 3),
    pveStatus: const SuroyPveStatusState(),
    book1BossSkill: const SuroyBook1BossSkillState(),
    aswangSkill: const SuroyAswangSkillState(
      balatKayoLastUsedRoundByBeing: <String, int>{'player_aswang_9': 1},
    ),
    tikbalangSkill: const SuroyTikbalangSkillState(
      ikotIkotLastUsedRoundByBeing: <String, int>{'player_tikbalang_10': 1},
    ),
    kapreSkill: const SuroyKapreSkillState(),
    playerManananggalSkill: const SuroyManananggalSkillState(),
    sirenaSkill: const SuroySirenaSkillState(),
    endgameActionsRemaining: 5, consumedOneShotIds: _consumed,
  ), isTrue);
  return target.runtimeId;
}

SuroyPixelCourt _court(WidgetTester tester) =>
    tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
SuroyPixelCombatHud _hud(WidgetTester tester) =>
    tester.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud));

Future<void> _open(
  WidgetTester tester, _TrackedPartyRepository repository,
  SuroyBook1EndgamePhase phase,
) async {
  final saved = await const SuroyPersistenceRepository().loadCampaign();
  expect(saved.succeeded, isTrue);
  expect(saved.value!.activeCheckpointId,
      const SuroyBook1EndgamePhaseCatalog().definitionFor(phase).savepointId);
  // The actual canonical route registry supplies the map. No QA preset.
  final route = const SuroyChapterRouteRegistry().resolve(saved.value);
  expect(route.destinationId, 'davao');
  expect(route.launchable, isTrue);
  await tester.pumpWidget(MaterialApp(home: SuroyAdventureHexMapScreen(
    mapId: route.destinationId, storyFacing: true, partyRepository: repository,
  )));
  for (var i = 0; i < 40 && find.byType(SuroyPixelCourt).evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(find.byType(SuroyPixelCourt), findsOneWidget);
  await tester.pump(const Duration(milliseconds: 200));
  expect(repository.saves, 0, reason: 'Resume must not rewrite reached party.');
  expect(tester.takeException(), isNull);
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 3));
  expect(tester.takeException(), isNull);
}

Future<SuroyBook1EndgameDecodedRuntimeState> _committed(
  WidgetTester tester, SuroyBook1EndgamePhase phase,
  {required int round, required int actions}
) async {
  // Attack/Pass callbacks start async commits. Wait for persisted evidence,
  // not only their synchronous action mutation or a fixed animation delay.
  for (var i = 0; i < 60; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    final saved = await const SuroyBook1EndgameRuntimeStateRepository()
        .loadForPhase(phase.name);
    if (saved?.combatTurn?.round == round &&
        saved?.endgameActionsRemaining == actions) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
      return saved!;
    }
  }
  fail('Timed out waiting for ${phase.name} round $round / $actions actions.');
}

Future<Map<String, Object?>> _runtimeJson(SuroyBook1EndgamePhase phase) async {
  final saved = await const SuroyBook1EndgameEncounterRepository()
      .loadForPhase(phase.name);
  expect(saved, isNotNull);
  return saved!.toJson();
}

Map<String, Object?> _visibleState(WidgetTester tester) => <String, Object?>{
  'beings': <String, Object?>{
    for (final b in _court(tester).beings)
      b.instanceId: <String, Object?>{
        'kind': b.beingId, 'owner': b.ownerId, 'hex': b.hex,
        'hp': b.hp, 'maxHp': b.maxHp,
      },
  },
  'defeatedGaba': _court(tester).defeatedGabaInstanceIds.toList()..sort(),
  'defeatedAllies': _court(tester).defeatedAlliedInstanceIds.toList()..sort(),
  'round': _hud(tester).round,
  'actions': _hud(tester).actionsRemaining,
  'objective': _hud(tester).objectiveProgress,
  'objectiveState': _hud(tester).objectiveState,
};

Future<void> _reopenAndCompare(
  WidgetTester tester, SuroyBook1EndgamePhase phase,
) async {
  // Drain transient attack/defeat presentation before comparing durable views.
  await tester.pump(const Duration(seconds: 3));
  final before = _visibleState(tester);
  final preferences = await SharedPreferences.getInstance();
  final encounterKey = SuroyBook1EndgameEncounterRepository.storageKeyForPhase(phase.name);
  final party = preferences.getString(_partyKey);
  final runtime = preferences.getString(encounterKey);
  final exploration = preferences.getString(SuroyBook1ExplorationState.persistenceNamespace);
  await _close(tester);
  await _open(tester, _TrackedPartyRepository(), phase);
  await tester.pump(const Duration(seconds: 3));
  expect(_visibleState(tester), before);
  expect(preferences.getString(_partyKey), party);
  expect(preferences.getString(encounterKey), runtime);
  expect(preferences.getString(SuroyBook1ExplorationState.persistenceNamespace), exploration);
}

void main() {
  for (final phase in <SuroyBook1EndgamePhase>[
    SuroyBook1EndgamePhase.ch16DavaoArrival,
    SuroyBook1EndgamePhase.ch16DavaoHoldGround,
  ]) {
    for (final kind in <SuroyPlayerBeingKind>[
      SuroyPlayerBeingKind.aswang, SuroyPlayerBeingKind.tikbalang,
    ]) {
      testWidgets('K26 ${phase.name} ${kind.name}: move attack resume Pass without wave replay',
          (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(1280, 720);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final targetId = await _seed(phase, kind);
        final seed = await _runtimeJson(phase);
        // K28.1: retain a historical snapshot without the optional owner.
        expect(seed.containsKey('duwendeSkill'), isFalse);
        final repository = _TrackedPartyRepository();
        await _open(tester, repository, phase);
        expect(await _runtimeJson(phase), seed,
            reason: 'Opening a historical snapshot must not rewrite it.');
        final attacker = _court(tester).beings.singleWhere(
          (b) => b.ownerId == 'player_a' && b.beingId == kind.name,
        );
        expect(attacker.hex, 20);
        final reached = await const SuroyBook1EndgameRuntimeStateRepository()
            .loadForPhase(phase.name);
        final target = reached!.pveRuntime!.enemies[targetId]!;
        final occupied = _court(tester).beings.map((b) => b.hex).toSet();
        final destination = SuroyCourt3x10Foundation.adjacentHexes(attacker.hex)
            .firstWhere((hex) => !occupied.contains(hex) &&
                _rules.hexDistance3x10(hex, target.hex) == 1);
        expect(await _court(tester).controls.onMoveRequested!(
          attacker.instanceId, destination,
        ), isTrue);
        await _committed(tester, phase, round: 3, actions: 4);
        expect(await _runtimeJson(phase), <String, Object?>{
          ...seed, 'endgameActionsRemaining': 4,
          // The first committed move captures the default Duwende owner.
          // Keep exact equality for every old field and all three new maps.
          'duwendeSkill': <String, Object?>{
            'punsoLastUsedRoundByBeingId': <String, int>{},
            'tabiTabiLastUsedRoundByBeingId': <String, int>{},
            'tabiTabiShieldByBeingId': <String, int>{},
          },
        });
        expect(repository.saves, 1);
        expect(_court(tester).beings.any((b) => b.instanceId == targetId), isTrue,
            reason: 'The target must be in current allied sight before the attack.');
        final attackId = kind == SuroyPlayerBeingKind.aswang
            ? 'aswang_pounce' : 'tikbalang_branch_throw';
        expect(await _court(tester).controls.onAttackRequested!(
          attacker.instanceId, attackId, targetId, target.hex,
        ), isTrue);
        final afterAttack = await _committed(tester, phase, round: 3, actions: 3);
        expect(afterAttack.pveRuntime!.enemies[targetId]!.isDefeated, isTrue);
        expect(afterAttack.consumedOneShotIds, _consumed);
        expect(afterAttack.pressure!.emittedWaveIds, <String>{
          'book1.endgame.davao.wave.1', 'book1.endgame.davao.wave.2',
        });
        expect(repository.saves, 2, reason: 'One party save per completed action.');
        final party = await const SuroyPlayerPartyRepository().loadForMap('davao');
        expect(party!.party.nextOrdinal, 13);
        expect(party.party.beings[attacker.instanceId]!.hex, destination);
        expect(party.party.beings[attacker.instanceId]!.hp,
            attacker.hp + (kind == SuroyPlayerBeingKind.aswang ? 8 : 0));
        expect(party.party.beings['player_duwende_12']!.isActive, isTrue);
        final attackSnapshot = await _runtimeJson(phase);
        await _reopenAndCompare(tester, phase);
        // Re-capture every live owner via a real second move. Equality here
        // detects an apply omission even if storage bytes survived reopening.
        expect(await _court(tester).controls.onMoveRequested!(
          attacker.instanceId, attacker.hex,
        ), isTrue);
        await _committed(tester, phase, round: 3, actions: 2);
        expect(await _runtimeJson(phase), <String, Object?>{
          ...attackSnapshot, 'endgameActionsRemaining': 2,
        });
        expect(_hud(tester).onPass, isNotNull);
        _hud(tester).onPass!();
        final third = await _committed(tester, phase, round: 4, actions: 5);
        expect(third.objective!.heldRounds, 3);
        expect(third.objective!.status, SuroyObjectiveStatus.completed);
        expect(third.pressure!.emittedWaveIds, <String>{
          'book1.endgame.davao.wave.1', 'book1.endgame.davao.wave.2',
          'book1.endgame.davao.wave.3',
        });
        expect(third.pveRuntime!.waves, hasLength(3));
        expect(third.pveRuntime!.waves['book1.endgame.davao.wave.3']!.enemyIds, hasLength(2));
        expect(third.pveRuntime!.nextRuntimeOrdinal,
            afterAttack.pveRuntime!.nextRuntimeOrdinal + 2);
        expect(third.pveRuntime!.enemies[targetId]!.isDefeated, isTrue);
        final thirdSnapshot = await _runtimeJson(phase);
        final completedCampaign = await const SuroyPersistenceRepository().loadCampaign();
        expect(completedCampaign.value!.storyFlags,
            contains(SuroyBook1EndgameDavaoProfile.completeFlag));
        await _reopenAndCompare(tester, phase);
        _hud(tester).onPass!();
        final fourth = await _committed(tester, phase, round: 5, actions: 5);
        expect(fourth.objective!.heldRounds, 3);
        expect(fourth.objective!.round, third.objective!.round);
        expect(fourth.pressure!.emittedWaveIds, third.pressure!.emittedWaveIds);
        expect(fourth.pveRuntime!.waves.keys.toSet(), third.pveRuntime!.waves.keys.toSet());
        expect(fourth.pveRuntime!.nextRuntimeOrdinal, third.pveRuntime!.nextRuntimeOrdinal);
        expect(fourth.consumedOneShotIds, _consumed);
        for (final entry in third.pveRuntime!.waves.entries) {
          expect(fourth.pveRuntime!.waves[entry.key]!.enemyIds, entry.value.enemyIds);
        }
        final campaign = await const SuroyPersistenceRepository().loadCampaign();
        expect(campaign.value!.activeCheckpointId,
            const SuroyBook1EndgamePhaseCatalog().definitionFor(phase).savepointId);
        _evidence['${phase.name}.${kind.name}'] = <String, Object?>{
          'afterAttack': attackSnapshot, 'afterThirdWave': thirdSnapshot,
          'afterNextPass': await _runtimeJson(phase),
          'screenReloadComparison': 'passed',
          'deviceProcessDeathTest': 'not performed by this widget test',
        };
        final directory = Platform.environment['SUROY_K1026_EVIDENCE_DIR'];
        if (directory != null && directory.isNotEmpty) {
          File('$directory${Platform.pathSeparator}K26_NORMAL_STORY_SAVE_RESUME.json')
              .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(_evidence));
        }
        await _close(tester);
      });
    }
  }
}
