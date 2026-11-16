import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_state.dart';

const _rules = SuroyDulaPveCombatRules();
const _combat = SuroyPveCombatRuntime(rules: _rules);
const _sipa = SuroyTikbalangSkillRuntime(
  combat: _combat,
  rules: _rules,
);
const _tikbalang = SuroyPlayerBeing(
  runtimeId: 'tikbalang',
  kind: SuroyPlayerBeingKind.tikbalang,
  hex: 0,
  maxHp: 60,
  hp: 60,
  attackDamage: 28,
  attackRange: 1,
);
const _allHexes = <int>[
  0,
  1,
  2,
  3,
  4,
  5,
  6,
  7,
  8,
  9,
  10,
  11,
  12,
  13,
  14,
  15,
  16,
  17,
  18,
  19,
  20,
  21,
  22,
  23,
  24,
  25,
  26,
  27,
  28,
  29,
];

SuroyPveEnemy _enemy({
  String id = 'gaba_target',
  SuroyGabaBeingKind being = SuroyGabaBeingKind.aswang,
  int hex = 1,
  int hp = 60,
}) =>
    SuroyPveEnemy(
      runtimeId: id,
      waveId: 'sipa_wave',
      being: being,
      modifiers: const <SuroyGabaModifier>{},
      hex: hex,
      maxHp: 60,
      hp: hp,
    );

void main() {
  group('M77.36K.10.58.2 Tikbalang Sipa Dula parity repair', () {
    test('Sipa damages and pushes Sirena boss one legal hex away', () {
      final state = const SuroyPveRuntime().spawnBook1Boss(
        state: const SuroyPveRuntimeState(),
        boss: SuroyBook1EndgameBoss.sirena,
        hex: 1,
        maxHp: 100,
      );
      final boss = state.activeBook1Bosses.single;

      final result = _sipa.useSipa(
        attacker: _tikbalang,
        pveState: state,
        skillState: const SuroyTikbalangSkillState(),
        targetId: boss.runtimeId,
        accessibleHexes: _allHexes,
        alliedOccupiedHexes: const <int>{0},
        round: 7,
      );

      expect(result.applied, isTrue);
      expect(result.damageApplied, 28);
      expect(result.pushDestination, 3);
      expect(result.pveState.book1Bosses[boss.runtimeId]!.hp, 72);
      expect(result.pveState.book1Bosses[boss.runtimeId]!.hex, 3);
      expect(
        _rules.hexDistance3x10(
          _tikbalang.hex,
          result.pveState.book1Bosses[boss.runtimeId]!.hex,
        ),
        2,
      );
    });

    test('lethal boss Sipa deals damage without moving the defeated boss', () {
      final state = const SuroyPveRuntime().spawnBook1Boss(
        state: const SuroyPveRuntimeState(),
        boss: SuroyBook1EndgameBoss.sirena,
        hex: 1,
        maxHp: 20,
      );
      final boss = state.activeBook1Bosses.single;

      final result = _sipa.useSipa(
        attacker: _tikbalang,
        pveState: state,
        skillState: const SuroyTikbalangSkillState(),
        targetId: boss.runtimeId,
        accessibleHexes: _allHexes,
        alliedOccupiedHexes: const <int>{0},
      );

      expect(result.damageApplied, 20);
      expect(result.pushDestination, isNull);
      expect(result.pveState.book1Bosses[boss.runtimeId]!.isDefeated, isTrue);
      expect(result.pveState.book1Bosses[boss.runtimeId]!.hex, 1);
    });

    test('ordinary GABA Sipa preserves bosses and treats boss hex as occupied', () {
      var state = SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{
          'gaba_target': _enemy(),
        },
      );
      state = const SuroyPveRuntime().spawnBook1Boss(
        state: state,
        boss: SuroyBook1EndgameBoss.sirena,
        hex: 3,
        maxHp: 100,
      );
      final boss = state.activeBook1Bosses.single;

      final result = _sipa.useSipa(
        attacker: _tikbalang,
        pveState: state,
        skillState: const SuroyTikbalangSkillState(),
        targetId: 'gaba_target',
        accessibleHexes: _allHexes,
        alliedOccupiedHexes: const <int>{0, 6},
      );

      expect(result.damageApplied, 28);
      expect(result.pushDestination, isNull);
      expect(result.pveState.enemies['gaba_target']!.hp, 32);
      expect(result.pveState.enemies['gaba_target']!.hex, 1);
      expect(result.pveState.book1Bosses[boss.runtimeId], same(boss));
      expect(result.message, contains('Push blocked'));
    });

    test('ordinary successful Sipa also preserves the live boss registry', () {
      var state = SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{
          'gaba_target': _enemy(),
        },
      );
      state = const SuroyPveRuntime().spawnBook1Boss(
        state: state,
        boss: SuroyBook1EndgameBoss.sirena,
        hex: 29,
        maxHp: 100,
      );
      final boss = state.activeBook1Bosses.single;

      final result = _sipa.useSipa(
        attacker: _tikbalang,
        pveState: state,
        skillState: const SuroyTikbalangSkillState(),
        targetId: 'gaba_target',
        accessibleHexes: _allHexes,
        alliedOccupiedHexes: const <int>{0},
      );

      expect(result.pushDestination, 3);
      expect(result.pveState.enemies['gaba_target']!.hex, 3);
      expect(result.pveState.book1Bosses[boss.runtimeId], same(boss));
    });

    test('Nakaugat Forest Kapre takes Sipa damage but resists push', () {
      final state = SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{
          'gaba_target': _enemy(being: SuroyGabaBeingKind.kapre),
        },
      );

      final result = _sipa.useSipa(
        attacker: _tikbalang,
        pveState: state,
        skillState: const SuroyTikbalangSkillState(),
        targetId: 'gaba_target',
        accessibleHexes: _allHexes,
        alliedOccupiedHexes: const <int>{0},
        targetForcedMovementImmune: true,
      );

      expect(result.damageApplied, 28);
      expect(result.pushDestination, isNull);
      expect(result.pveState.enemies['gaba_target']!.hex, 1);
      expect(result.message, contains('NAKAUGAT'));
    });

    test('live Court routes ordinary and boss pushes through move presentation',
        () {
      final source = File(
        'lib/features/suroy/presentation/'
        'suroy_adventure_hex_map_screen.dart',
      ).readAsStringSync();

      expect(
        source,
        contains('_gabaMoveFromHexById[targetId] = targetBeforeSipa.hex'),
      );
      expect(
        source,
        contains('_gabaMoveSerialById[targetId] = ++_gabaVisualEventSerial'),
      );
      expect(
        source,
        contains("attackId == 'tikbalang_wild_kick'"),
      );
      expect(
        source,
        contains('_gabaMoveFromHexById[bossTarget.runtimeId] = bossTarget.hex'),
      );
      expect(
        source,
        contains('_activeTikbalangSkillRuntime.useSipa('),
      );
    });
  });
}
