import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';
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

// Use the same Story spawn gateway as live pressure and authored QA. It
// applies full-wave capacity and Story manifestation life (50 HP -> 10 HP). With
// seed zero and two free candidates, Wave 2's Aswang spawns at hex 26, matching
// the rejected target in QA_ATTACK_TRACE.txt. No synthetic modifier override.
SuroyPveRuntimeState _spawnWave(int sequence) {
  final emitted = const SuroyObjectivePressureEngine().resolve(
    profile: SuroyBook1EndgameDavaoProfile.pressure,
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
  test('authored Davao Aswang spawns retain normal targetability in both waves', () {
    for (final sequence in <int>[2, 3]) {
      final state = _spawnWave(sequence);
      final enemy = state.activeEnemies.singleWhere(
          (enemy) => enemy.being == SuroyGabaBeingKind.aswang);
      expect(enemy.modifiers, isEmpty);
      expect(enemy.waveId, 'book1.endgame.davao.wave.$sequence');
      expect(enemy.maxHp, 10);
      expect(enemy.hp, 10);
      expect(state.waves, hasLength(1));
      expect(state.waves[enemy.waveId]!.enemyIds, contains(enemy.runtimeId));
      if (sequence == 3) {
        final tikbalang = state.activeEnemies.singleWhere(
            (enemy) => enemy.being == SuroyGabaBeingKind.tikbalang);
        expect(tikbalang.modifiers, <SuroyGabaModifier>{SuroyGabaModifier.relentless});
      }
    }
  });

  test('recorded Hagis-Sanga hex 20 to Wave 2 Aswang hex 26 now applies', () {
    final state = _spawnWave(2);
    final target = state.activeEnemies.singleWhere(
        (enemy) => enemy.being == SuroyGabaBeingKind.aswang);
    final other = state.activeEnemies.singleWhere(
        (enemy) => enemy.being == SuroyGabaBeingKind.duwende);
    expect(target.hex, 26);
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

  test('Tik-tik hits the corrected Wave 2 entity at two hexes and heals normally', () {
    final state = _spawnWave(2);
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
      final state = _spawnWave(2);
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
