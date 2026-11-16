import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_runtime_controller.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_combatant.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_story_gaba_spawn_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

SuroyPveEnemy enemy(String id, int hex,
        {Set<SuroyGabaModifier> modifiers = const <SuroyGabaModifier>{}}) =>
    SuroyPveEnemy(
      runtimeId: id,
      waveId: 'existing',
      being: SuroyGabaBeingKind.aswang,
      modifiers: modifiers,
      hex: hex,
      maxHp: 50,
      hp: 50,
    );

SuroyObjectivePressureDirective wave({String id = 'wave', int count = 2}) =>
    SuroyObjectivePressureDirective(
      waveId: id,
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(being: SuroyGabaBeingKind.aswang, count: count),
      ],
    );

const boss = SuroyBook1BossCombatant(
  runtimeId: 'authored_boss',
  boss: SuroyBook1EndgameBoss.manananggal,
  hex: 28,
  maxHp: 45,
  hp: 31,
);

const exactRules = SuroyDulaPveCombatRules();

// A three-hex route drawn from the real copied court topology, not guessed IDs.
List<int> route() {
  for (var a = 0; a < 30; a++) {
    for (var b = 0; b < 30; b++) {
      if (exactRules.hexDistance3x10(a, b) != 1) continue;
      for (var c = 0; c < 30; c++) {
        if (exactRules.hexDistance3x10(b, c) == 1 &&
            exactRules.hexDistance3x10(a, c) == 2) return <int>[a, b, c];
      }
    }
  }
  throw StateError('No legal three-hex route in court topology.');
}

void main() {
  const runtime = SuroyPveRuntime();
  const storySpawn = SuroyStoryGabaSpawnRuntime();

  test('Story deduplicates candidates and keeps deterministic free placement', () {
    final first = storySpawn.applyDirective(
      state: const SuroyPveRuntimeState(), directive: wave(),
      spawnCandidates: <int>[0, 0, 1, 2], seed: 7, reservedHexes: <int>{1},
    );
    final repeated = storySpawn.applyDirective(
      state: const SuroyPveRuntimeState(), directive: wave(),
      spawnCandidates: <int>[0, 0, 1, 2], seed: 7, reservedHexes: <int>{1},
    );
    expect(first.spawned, hasLength(2));
    expect(first.spawned.map((e) => e.hex).toSet(), <int>{0, 2});
    expect(first.spawned.map((e) => e.hex), repeated.spawned.map((e) => e.hex));
    final insufficient = storySpawn.applyDirective(
      state: const SuroyPveRuntimeState(), directive: wave(count: 3),
      spawnCandidates: <int>[0, 0, 1, 2], seed: 7, reservedHexes: <int>{1},
    );
    expect(insufficient.spawned, isEmpty);
    expect(insufficient.state.waves, isEmpty);
  });

  test('full or insufficient entry space leaves the whole wave unconsumed', () {
    const state = SuroyPveRuntimeState(nextRuntimeOrdinal: 12);
    for (final reserved in <Set<int>>[<int>{0, 1}, <int>{0}]) {
      final result = storySpawn.applyDirective(
        state: state, directive: wave(), spawnCandidates: <int>[0, 1],
        seed: 1, reservedHexes: reserved,
      );
      expect(result.state, same(state));
      expect(result.spawned, isEmpty);
      expect(result.state.waves, isEmpty);
      expect(result.state.nextRuntimeOrdinal, 12);
    }
    expect(storySpawn.applyDirective(
      state: state, directive: wave(), spawnCandidates: <int>[], seed: 1,
    ).state, same(state));
  });

  test('strict capacity is an opt-in of the same runtime', () {
    const state = SuroyPveRuntimeState(nextRuntimeOrdinal: 9);
    final legacy = runtime.applyDirective(
      state: state, directive: wave(), spawnCandidates: <int>[0, 1],
      seed: 5, reservedHexes: <int>{0},
    );
    final strict = runtime.applyDirective(
      state: state, directive: wave(), spawnCandidates: <int>[0, 1],
      seed: 5, reservedHexes: <int>{0}, requireFullWaveCapacity: true,
    );
    expect(legacy.spawned, hasLength(2));
    expect(legacy.state.nextRuntimeOrdinal, 11);
    expect(strict.state, same(state));
    expect(strict.spawned, isEmpty);
    final story = const SuroyStoryGabaSpawnRuntime(runtime: runtime).applyDirective(
      state: state, directive: wave(), spawnCandidates: <int>[0, 1],
      seed: 5, reservedHexes: <int>{0},
    );
    expect(story.state, same(state));
    expect(story.spawned, isEmpty);
  });

  test('M58 final replay wave survives crowded entries and emits only once', () {
    const replay = SuroyReplayRuntime();
    for (var seed = 0; seed < 16; seed++) {
      var run = replay.beginLostKey(seed: seed);
      run = replay.searchAtHex(
        session: run, hex: run.objectiveState.itemHexes['lost_key']!,
        carrierBeingId: 'carrier',
      ).session;
      expect(run.pveState.activeEnemies, hasLength(4));
      if (seed == 5) {
        final occupied = run.pveState.activeEnemies.map((e) => e.hex).toSet();
        expect(<int>[0, 1, 2, 27, 28, 29]
            .where((hex) => hex != 27 && !occupied.contains(hex)), hasLength(1));
      }
      final extracted = replay.reachExtraction(
        session: run, hex: 27, carrierBeingId: 'carrier',
      );
      expect(extracted.session.completed, isTrue);
      expect(extracted.spawnedEnemyIds, hasLength(2));
      expect(extracted.session.pveState.activeEnemies, hasLength(6));
      expect(extracted.session.pveState.nextRuntimeOrdinal, 7);
      expect(extracted.session.pressureState.emittedWaveIds,
          contains('lost_key.extraction_pressure'));
      final again = replay.reachExtraction(
        session: extracted.session, hex: 27, carrierBeingId: 'carrier',
      );
      expect(again.spawnedEnemyIds, isEmpty);
      expect(again.session.pveState.nextRuntimeOrdinal, 7);
    }
  });

  test('waiting wave can retry once when room opens, preserving Story life', () {
    const state = SuroyPveRuntimeState(nextRuntimeOrdinal: 12);
    final blocked = storySpawn.applyDirective(
      state: state, directive: wave(), spawnCandidates: <int>[0, 1, 2],
      seed: 1, reservedHexes: <int>{0, 1},
    );
    final admitted = storySpawn.applyDirective(
      state: blocked.state, directive: wave(), spawnCandidates: <int>[0, 1, 2],
      seed: 1, reservedHexes: <int>{0},
    );
    expect(admitted.spawned.map((e) => e.hex).toSet(), <int>{1, 2});
    expect(admitted.spawned.map((e) => e.runtimeId).toSet(), hasLength(2));
    expect(admitted.spawned.every((e) => e.maxHp == 10 && e.hp == 10), isTrue);
    expect(admitted.state.nextRuntimeOrdinal, 14);
    final duplicate = storySpawn.applyDirective(
      state: admitted.state, directive: wave(),
      spawnCandidates: <int>[0, 1, 2], seed: 1,
    );
    expect(duplicate.spawned, isEmpty);
    expect(duplicate.state, same(admitted.state));
  });

  test('spawn excludes allied split bodies, enemies and separate bosses', () {
    const ally = SuroyPlayerBeing(
      runtimeId: 'allied_split', kind: SuroyPlayerBeingKind.manananggal,
      hex: 0, secondaryHex: 1, maxHp: 45, hp: 45,
      attackDamage: 20, attackRange: 1,
    );
    final active = enemy('existing', 2);
    final defeated = enemy('defeated', 27).copyWith(status: SuroyPveUnitStatus.defeated);
    final state = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{active.runtimeId: active, defeated.runtimeId: defeated},
      book1Bosses: const <String, SuroyBook1BossCombatant>{'authored_boss': boss},
    );
    final result = storySpawn.applyDirective(
      state: state, directive: wave(), spawnCandidates: <int>[0, 1, 2, 27, 28, 29],
      seed: 1, reservedHexes: ally.occupiedHexes,
    );
    expect(result.spawned.map((e) => e.hex).toSet(), <int>{27, 29});
    expect(result.state.book1Bosses, same(state.book1Bosses));
    expect(result.state.book1Bosses['authored_boss']!.hp, 31);
    final afterDefeat = runtime.defeatEnemy(result.state, result.spawned.first.runtimeId);
    expect(afterDefeat.book1Bosses, same(state.book1Bosses));
  });

  test('held step and emitted ledger survive a blocked attempt and codec round trip', () {
    const definition = SuroyBook1EndgameDavaoProfile.objective;
    const profile = SuroyBook1EndgameDavaoProfile.pressure;
    const controller = SuroyStoryObjectiveRuntimeController();
    const pressureEngine = SuroyObjectivePressureEngine();
    final hold = controller.begin(definition);
    const ledger = SuroyObjectivePressureState();
    final attempt = controller.completeHoldCombatRound(
      definition: definition, state: hold, completedCombatRound: 1,
      currentHex: definition.holdHexes.first,
    );
    final pressure = pressureEngine.resolve(
      profile: profile, state: ledger, trigger: attempt.pressureTrigger!,
      progressSequence: attempt.pressureSequence,
    );
    final blocked = storySpawn.applyDirective(
      state: const SuroyPveRuntimeState(), directive: pressure.directives.single,
      spawnCandidates: <int>[0, 1], seed: 1, reservedHexes: <int>{0},
    );
    expect(blocked.state.waves, isEmpty);
    // A rejected transaction retains the previous objective and ledger.
    final restoredHold = SuroyBook1EndgameRuntimeStateCodec.objectiveFromJson(
      SuroyBook1EndgameRuntimeStateCodec.objectiveToJson(hold),
    );
    final restoredLedger = SuroyBook1EndgameRuntimeStateCodec.pressureFromJson(
      SuroyBook1EndgameRuntimeStateCodec.pressureToJson(ledger),
    );
    final retry = controller.completeHoldCombatRound(
      definition: definition, state: restoredHold, completedCombatRound: 2,
      currentHex: definition.holdHexes.first,
    );
    final retryPressure = pressureEngine.resolve(
      profile: profile, state: restoredLedger, trigger: retry.pressureTrigger!,
      progressSequence: retry.pressureSequence,
    );
    expect(retry.state.heldRounds, 1);
    expect(retryPressure.directives.single.waveId, profile.waves.first.id);
    final admitted = storySpawn.applyDirective(
      state: blocked.state, directive: retryPressure.directives.single,
      spawnCandidates: <int>[0, 1], seed: 1,
    );
    expect(admitted.spawned, hasLength(2));
    expect(pressureEngine.resolve(
      profile: profile, state: retryPressure.state,
      trigger: retry.pressureTrigger!, progressSequence: retry.pressureSequence,
    ).directives, isEmpty);
  });

  for (final randomized in <bool>[false, true]) {
    test('movement blocks untargetable occupied route (randomized=$randomized)', () {
      final path = route();
      final mover = enemy('mover', path[0],
          modifiers: const <SuroyGabaModifier>{SuroyGabaModifier.relentless});
      final state = SuroyPveRuntimeState(enemies: <String, SuroyPveEnemy>{'mover': mover});
      final targets = <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'visible_target', hex: path[2], hp: 100),
      ];
      final result = const SuroyPveEnemyTurnEngine(rules: exactRules).resolveAgainstTargets(
        state: state, targets: targets, accessibleHexes: path,
        reservedHexes: <int>{path[1]},
        randomizedMoveEnemyIds: randomized ? <String>{'mover'} : <String>{},
      );
      expect(result.state.enemies['mover']!.hex, path[0]);
      expect(result.movedEnemyIds, isEmpty);
      final free = const SuroyPveEnemyTurnEngine(rules: exactRules).resolveAgainstTargets(
        state: state, targets: targets, accessibleHexes: path,
      );
      expect(free.state.enemies['mover']!.hex, path[1]);
    });
  }

  test('predicted defeat cannot release an ally hex before shield resolution', () {
    final path = route();
    final moverHex = path[0];
    final allyHex = path[1];
    final otherTargetHex = path[2];
    final attackerHex = List<int>.generate(30, (i) => i).firstWhere((hex) =>
        !path.contains(hex) && exactRules.hexDistance3x10(hex, allyHex) == 1);
    final state = SuroyPveRuntimeState(enemies: <String, SuroyPveEnemy>{
      'a_attacker': enemy('a_attacker', attackerHex),
      'z_mover': enemy('z_mover', moverHex),
    });
    final result = const SuroyPveEnemyTurnEngine(rules: exactRules).resolveAgainstTargets(
      state: state,
      targets: <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'a_fragile', hex: allyHex, hp: 1),
        SuroyPveEnemyTarget(runtimeId: 'z_other', hex: otherTargetHex, hp: 100),
      ],
      accessibleHexes: <int>[...path, attackerHex],
    );
    final attack = result.actions.firstWhere((a) => a.enemyId == 'a_attacker');
    expect(attack.targetBeingId, 'a_fragile');
    expect(attack.damage, greaterThanOrEqualTo(1));
    final absorption = SuroyDuwendeSkillState(
      tabiTabiShieldByBeingId: <String, int>{'a_fragile': attack.damage},
    ).absorbDamage(runtimeId: 'a_fragile', damage: attack.damage);
    expect(absorption.damageAfterShield, 0);
    expect(result.state.enemies['z_mover']!.hex, isNot(allyHex));
  });

  test('ordinary enemy movement respects and preserves a separate boss', () {
    final path = route();
    final mover = enemy('mover', path[0]);
    final blockingBoss = boss.copyWith(hex: path[1]);
    final state = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{'mover': mover},
      book1Bosses: <String, SuroyBook1BossCombatant>{boss.runtimeId: blockingBoss},
    );
    final target = SuroyPveEnemyTarget(runtimeId: 'target', hex: path[2], hp: 100);
    final blocked = const SuroyPveEnemyTurnEngine(rules: exactRules).resolveAgainstTargets(
      state: state, targets: <SuroyPveEnemyTarget>[target], accessibleHexes: path,
    );
    expect(blocked.movedEnemyIds, isEmpty);
    final outside = List<int>.generate(30, (i) => i).firstWhere((i) => !path.contains(i));
    final freeState = SuroyPveRuntimeState(
      enemies: state.enemies,
      book1Bosses: <String, SuroyBook1BossCombatant>{boss.runtimeId: boss.copyWith(hex: outside)},
    );
    final moved = const SuroyPveEnemyTurnEngine(rules: exactRules).resolveAgainstTargets(
      state: freeState, targets: <SuroyPveEnemyTarget>[target], accessibleHexes: path,
    );
    expect(moved.state.enemies['mover']!.hex, path[1]);
    expect(moved.state.book1Bosses, same(freeState.book1Bosses));
  });

  test('adjacent attack remains legal while its occupied hex blocks movement', () {
    final path = route();
    final result = const SuroyPveEnemyTurnEngine(rules: exactRules).resolveAgainstTargets(
      state: SuroyPveRuntimeState(enemies: <String, SuroyPveEnemy>{'gaba': enemy('gaba', path[0])}),
      targets: <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'allied_tikbalang', hex: path[1], hp: 60),
      ],
      accessibleHexes: path, reservedHexes: <int>{path[1]},
    );
    expect(result.actions.single.kind, SuroyPveEnemyTurnKind.attack);
    expect(result.actions.single.targetBeingId, 'allied_tikbalang');
    expect(result.totalPlayerDamage, greaterThan(0));
    expect(result.state.enemies['gaba']!.hex, path[0]);
  });

  final screen = File('lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart').readAsStringSync();
  String block(String start, String end) {
    final a = screen.indexOf(start);
    final b = screen.indexOf(end, a + 1);
    expect(a, greaterThanOrEqualTo(0));
    expect(b, greaterThan(a));
    return screen.substring(a, b);
  }

  test('live Pass uses actual party footprints for both movement and spawning', () {
    final turn = block('void _runGabaTurn()', '// M77.36K.10.21: physical occupancy');
    expect(RegExp(r'reservedHexes:\s*<int>\{\s*for \(final being in partyForGabaTurn.activeBeings\)\s*\.\.\.being.occupiedHexes,').hasMatch(turn), isTrue);
    final pressure = block('Set<int> get _occupiedPressureSpawnHexes', 'Future<void> _runObjectiveInteraction');
    expect(pressure, contains('for (final being in _playerParty.activeBeings) ...being.occupiedHexes'));
    expect(pressure, contains('for (final boss in _pveState.activeBook1Bosses) boss.hex'));
    expect(pressure, contains('requireFullWaveCapacity: true'));
    final gateway = File(
      'lib/features/suroy/pve/domain/suroy_story_gaba_spawn_runtime.dart',
    ).readAsStringSync();
    expect(gateway, contains('requireFullWaveCapacity: true'));
    expect(RegExp(r'reservedHexes: _occupiedPressureSpawnHexes').allMatches(pressure), hasLength(2));
    expect(pressure.indexOf('return false;'), lessThan(pressure.indexOf('_pressureState = pressure.state;')));
    expect(pressure.indexOf('return false;'), lessThan(pressure.indexOf('_pveState = nextPve;')));
    final round = block('Future<void> _completeAutomaticSiegeRound()', '// M77.36K.10.20 END:');
    expect(round, contains('_objectiveState = pressureApplied ? result.state : state'));
    // The earlier boss-only branch also saves a round, then returns. Verify
    // Hold Ground's own save after its durable objective/pressure mutation.
    final holdMutation = round.indexOf('_objectiveState = pressureApplied');
    final holdSave = round.indexOf('await _saveCanonicalDavaoPartyAndRuntime()', holdMutation);
    expect(holdMutation, greaterThanOrEqualTo(0));
    expect(holdSave, greaterThan(holdMutation));
    expect(holdSave, lessThan(round.indexOf('await _commitObjectiveCompletion();')));
    expect(round, contains('_objectiveState?.status == SuroyObjectiveStatus.completed'));
    expect(round, contains('if (!saved || !mounted) return;'));
  });

  test('QA seed records admitted waves only and keeps player saves isolated', () {
    final qa = block('void _seedQaPressure(int waveCount)', 'Map<int, Set<int>> get _adjacency');
    expect(qa, contains('..._occupiedPressureSpawnHexes'));
    expect(qa.indexOf('if (!spawn.state.waves.containsKey(directive.waveId)) return;'), lessThan(qa.indexOf('_pressureState = pressure.state;')));
    expect(qa, isNot(contains('Repository')));
    expect(qa, isNot(contains('_save')));
    expect(screen, contains('final seededHoldRounds = _pressureState.emittedWaveIds.length;'));
    expect(screen, isNot(contains('SuroyGabaBeingKind.manananggal')));
  });
}
