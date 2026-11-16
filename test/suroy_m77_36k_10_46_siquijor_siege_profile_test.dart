import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_engine.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_siquijor_return.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siquijor_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_story_gaba_spawn_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_state.dart';

const _rules = SuroyDulaPveCombatRules();
const _combat = SuroyPveCombatRuntime(rules: _rules);

// Exercise the authored Siquijor pressure through the existing Story spawn
// gateway, retaining its 20-percent manifestation HP and real combat rules.
SuroyPveRuntimeState _spawnWave(int sequence) {
  final emitted = const SuroyObjectivePressureEngine().resolve(
    profile: SuroyBook1EndgameSiquijorProfile.pressure,
    state: const SuroyObjectivePressureState(),
    trigger: SuroyObjectivePressureTrigger.onHoldProgress,
    progressSequence: sequence,
  );
  expect(emitted.directives, hasLength(1));
  final spawned = const SuroyStoryGabaSpawnRuntime().applyDirective(
    state: const SuroyPveRuntimeState(),
    directive: emitted.directives.single,
    spawnCandidates: <int>[26, 28],
    seed: 0,
    reservedHexes: <int>{20},
  );
  expect(spawned.spawned, hasLength(2));
  return spawned.state;
}

SuroyPlayerBeing _ally(SuroyPlayerBeingKind kind, int hex) => SuroyPlayerBeing(
  runtimeId: 'ally_${kind.name}',
  kind: kind,
  hex: hex,
  maxHp: 60,
  hp: 30,
  attackDamage: 28,
  attackRange: 1,
);

void main() {

  test('K46 landing formation anchors the existing three-round objective', () {
    final party = const SuroyBook1SiquijorReturnFactory().relocate(
      const SuroyBook1EndgameAuthoredParty().ensureBiringanOpening(const SuroyPlayerPartyState()));
    expect(party.activeBeings.singleWhere((b) => b.kind == SuroyPlayerBeingKind.kapre).hex,
      SuroyBook1EndgameSiquijorProfile.kapreAnchorHex);
    expect(SuroyBook1EndgameSiquijorProfile.healingAffinityHexes, {8, 3, 9, 10, 11, 6, 7});
    const objective = SuroyBook1EndgameSiquijorProfile.objective;
    const engine = SuroyObjectiveEngine();
    var state = engine.begin(objective);
    var pressure = const SuroyObjectivePressureState();
    var pve = const SuroyPveRuntimeState();
    final reserved = {3, for (final b in party.activeBeings) ...b.occupiedHexes};
    for (var round = 1; round <= 3; round++) {
      state = engine.advanceRound(objective, state, playerHoldingRequiredHex: true);
      final emitted = const SuroyObjectivePressureEngine().resolve(
        profile: SuroyBook1EndgameSiquijorProfile.pressure, state: pressure,
        trigger: SuroyObjectivePressureTrigger.onHoldProgress, progressSequence: state.heldRounds);
      expect(emitted.directives, hasLength(1));
      final spawned = const SuroyStoryGabaSpawnRuntime().applyDirective(
        state: pve, directive: emitted.directives.single,
        spawnCandidates: SuroyBook1EndgameSiquijorProfile.spawnCandidates,
        seed: 1, reservedHexes: reserved);
      expect(spawned.spawned, hasLength(2));
      expect(spawned.spawned.any((e) => reserved.contains(e.hex)), isFalse);
      pressure = emitted.state;
      pve = spawned.state;
      for (final enemy in spawned.spawned) {
        pve = const SuroyPveRuntime().defeatEnemy(pve, enemy.runtimeId);
      }
    }
    expect(state.status, SuroyObjectiveStatus.completed);
    expect(state.heldRounds, 3);
    expect(pressure.emittedWaveIds, hasLength(3));
    expect(pve.completedWaveIds, hasLength(3));
    expect(engine.advanceRound(objective, state, playerHoldingRequiredHex: true), same(state));
    final repeated = const SuroyObjectivePressureEngine().resolve(
      profile: SuroyBook1EndgameSiquijorProfile.pressure, state: pressure,
      trigger: SuroyObjectivePressureTrigger.onHoldProgress, progressSequence: 3);
    expect(repeated.directives, isEmpty);
    final fourth = const SuroyObjectivePressureEngine().resolve(
      profile: SuroyBook1EndgameSiquijorProfile.pressure, state: pressure,
      trigger: SuroyObjectivePressureTrigger.onHoldProgress, progressSequence: 4);
    expect(fourth.directives, isEmpty);
    expect(pve.book1Bosses, isEmpty);
  });


  test('all Siquijor waves reserve occupied entries and wait intact for capacity', () {
    final candidates = SuroyBook1EndgameSiquijorProfile.spawnCandidates;
    for (final sequence in <int>[1, 2, 3]) {
      final directive = const SuroyObjectivePressureEngine().resolve(
        profile: SuroyBook1EndgameSiquijorProfile.pressure,
        state: const SuroyObjectivePressureState(),
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        progressSequence: sequence,
      ).directives.single;
      const start = SuroyPveRuntimeState(nextRuntimeOrdinal: 12);
      final blocked = const SuroyStoryGabaSpawnRuntime().applyDirective(
        state: start, directive: directive, spawnCandidates: candidates,
        seed: 0, reservedHexes: candidates.skip(1).toSet(),
      );
      expect(blocked.spawned, isEmpty);
      expect(blocked.state, same(start));
      expect(blocked.state.waves, isEmpty);
      expect(blocked.state.nextRuntimeOrdinal, 12);
      final reserved = candidates.skip(2).toSet();
      final admitted = const SuroyStoryGabaSpawnRuntime().applyDirective(
        state: blocked.state, directive: directive, spawnCandidates: candidates,
        seed: 0, reservedHexes: reserved,
      );
      expect(admitted.spawned, hasLength(2));
      expect(admitted.spawned.map((e) => e.hex).toSet(), candidates.take(2).toSet());
      expect(admitted.spawned.any((e) => reserved.contains(e.hex)), isFalse);
      final repeated = const SuroyStoryGabaSpawnRuntime().applyDirective(
        state: admitted.state, directive: directive, spawnCandidates: candidates,
        seed: 0, reservedHexes: reserved,
      );
      expect(repeated.spawned, isEmpty);
      expect(repeated.state, same(admitted.state));
    }
  });

  test('authored Siquijor Aswang cannot move through an occupied allied body', () {
    final original = _spawnWave(1);
    final aswang = original.activeEnemies.singleWhere(
        (enemy) => enemy.being == SuroyGabaBeingKind.aswang);
    final occupied = original.activeEnemies.map((e) => e.hex).toSet();
    final routes = <List<int>>[];
    for (var middle = 0; middle < 30; middle++) {
      if (occupied.contains(middle) || _rules.hexDistance3x10(aswang.hex, middle) != 1) continue;
      for (var end = 0; end < 30; end++) {
        if (!occupied.contains(end) && _rules.hexDistance3x10(middle, end) == 1 &&
            _rules.hexDistance3x10(aswang.hex, end) == 2) {
          routes.add(<int>[aswang.hex, middle, end]);
        }
      }
    }
    expect(routes, isNotEmpty);
    final route = routes.first;
    final targets = <SuroyPveEnemyTarget>[
      SuroyPveEnemyTarget(runtimeId: 'allied_target', hex: route[2], hp: 100),
    ];
    for (final randomized in <bool>[false, true]) {
      final blocked = const SuroyPveEnemyTurnEngine(rules: _rules).resolveAgainstTargets(
        state: original, targets: targets, accessibleHexes: route,
        reservedHexes: <int>{route[1]},
        randomizedMoveEnemyIds: randomized ? <String>{aswang.runtimeId} : <String>{},
      );
      expect(blocked.state.enemies[aswang.runtimeId]!.hex, aswang.hex);
      expect(blocked.movedEnemyIds, isNot(contains(aswang.runtimeId)));
    }
    final free = const SuroyPveEnemyTurnEngine(rules: _rules).resolveAgainstTargets(
      state: original, targets: targets, accessibleHexes: route,
    );
    expect(free.state.enemies[aswang.runtimeId]!.hex, route[1]);
  });

  test('authored Siquijor Aswang spawns retain normal targetability in both waves', () {
    for (final sequence in <int>[1, 3]) {
      final state = _spawnWave(sequence);
      final enemy = state.activeEnemies.singleWhere(
          (enemy) => enemy.being == SuroyGabaBeingKind.aswang);
      expect(enemy.modifiers, sequence == 1 ? <SuroyGabaModifier>{} : <SuroyGabaModifier>{SuroyGabaModifier.frenzied});
      expect(enemy.waveId, 'book1.endgame.siquijor.wave.$sequence');
      expect(enemy.maxHp, 10);
      expect(enemy.hp, 10);
      expect(state.waves, hasLength(1));
      expect(state.waves[enemy.waveId]!.enemyIds, contains(enemy.runtimeId));
      if (sequence == 3) {
        final kapre = state.activeEnemies.singleWhere(
            (enemy) => enemy.being == SuroyGabaBeingKind.kapre);
        expect(kapre.modifiers, <SuroyGabaModifier>{SuroyGabaModifier.relentless});
      }
    }
  });

  test('Hagis-Sanga hits authored Siquijor Wave 1 Aswang at two hexes', () {
    final state = _spawnWave(1);
    final target = state.activeEnemies.singleWhere(
        (enemy) => enemy.being == SuroyGabaBeingKind.aswang);
    final other = state.activeEnemies.singleWhere(
        (enemy) => enemy.being == SuroyGabaBeingKind.duwende);
    expect(target.hex, 28);
    expect(_rules.hexDistance3x10(20, target.hex), 2);
    final result = const SuroyTikbalangSkillRuntime(
      combat: _combat, rules: _rules,
    ).useHagisSanga(
      attacker: _ally(SuroyPlayerBeingKind.tikbalang, 20),
      pveState: state,
      skillState: const SuroyTikbalangSkillState(),
      targetId: target.runtimeId,
    );
    expect(result.applied, isTrue);
    expect(result.damageApplied, 10);
    expect(result.pveState.enemies[target.runtimeId]!.isDefeated, isTrue);
    expect(result.pveState.enemies[other.runtimeId], same(other));
    expect(result.pveState.nextRuntimeOrdinal, state.nextRuntimeOrdinal);
    expect(result.pveState.waves, state.waves);
  });

  test('Tik-tik hits the corrected Wave 1 entity at two hexes and heals normally', () {
    final state = _spawnWave(1);
    final target = state.activeEnemies.singleWhere(
        (enemy) => enemy.being == SuroyGabaBeingKind.aswang);
    final attacker = _ally(SuroyPlayerBeingKind.aswang, 20);
    final party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{attacker.runtimeId: attacker},
    );
    final result = const SuroyAswangSkillRuntime(combat: _combat).useTikTik(
      attacker: attacker, partyState: party, pveState: state,
      targetId: target.runtimeId,
    );
    expect(result.applied, isTrue);
    expect(result.damageApplied, 10);
    expect(result.healingApplied, 8);
    expect(result.partyState.beings[attacker.runtimeId]!.hp, 38);
    expect(result.pveState.enemies[target.runtimeId]!.isDefeated, isTrue);
  });

  for (final kind in <SuroyPlayerBeingKind>[
    SuroyPlayerBeingKind.aswang, SuroyPlayerBeingKind.tikbalang,
  ]) {
    test('${kind.name} retains its normal range against corrected GABA Aswang', () {
      final state = _spawnWave(1);
      final target = state.activeEnemies.singleWhere(
          (enemy) => enemy.being == SuroyGabaBeingKind.aswang);
      final maximum = kind == SuroyPlayerBeingKind.aswang ? 2 : 3;
      for (final distance in <int>[1, maximum, maximum + 1]) {
        final occupied = state.activeEnemies.map((enemy) => enemy.hex).toSet();
        final hex = List<int>.generate(30, (i) => i).firstWhere((hex) =>
            !occupied.contains(hex) &&
            _rules.hexDistance3x10(hex, target.hex) == distance);
        final attacker = _ally(kind, hex);
        final shouldApply = distance <= maximum;
        if (kind == SuroyPlayerBeingKind.aswang) {
          final party = SuroyPlayerPartyState(
            beings: <String, SuroyPlayerBeing>{attacker.runtimeId: attacker},
          );
          final result = const SuroyAswangSkillRuntime(combat: _combat).useTikTik(
            attacker: attacker, partyState: party, pveState: state,
            targetId: target.runtimeId,
          );
          expect(result.applied, shouldApply);
          if (!shouldApply) {
            expect(result.kind, SuroyAswangSkillResultKind.outOfRange);
            expect(result.pveState, same(state));
            expect(result.partyState, same(party));
            expect(result.damageApplied, 0);
            expect(result.healingApplied, 0);
          }
        } else {
          const skillState = SuroyTikbalangSkillState();
          final result = const SuroyTikbalangSkillRuntime(
            combat: _combat, rules: _rules,
          ).useHagisSanga(
            attacker: attacker, pveState: state, skillState: skillState,
            targetId: target.runtimeId,
          );
          expect(result.applied, shouldApply);
          if (!shouldApply) {
            expect(result.kind, SuroyTikbalangSkillResultKind.outOfRange);
            expect(result.pveState, same(state));
            expect(result.skillState, same(skillState));
            expect(result.damageApplied, 0);
          }
        }
      }
    });
  }
}
