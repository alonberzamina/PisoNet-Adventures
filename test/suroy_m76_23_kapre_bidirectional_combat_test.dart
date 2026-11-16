import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M76.23 allied Kapre Hampas damages adjacent GABA', () {
    const kapre = SuroyPlayerBeing(
      runtimeId: 'ally_kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 14,
      maxHp: 80,
      hp: 80,
      attackDamage: 32,
      attackRange: 1,
    );
    const gaba = SuroyPveEnemy(
      runtimeId: 'gaba_aswang',
      waveId: 'w',
      being: SuroyGabaBeingKind.aswang,
      modifiers: <SuroyGabaModifier>{},
      hex: 15,
      maxHp: 50,
      hp: 50,
    );
    const state = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{'gaba_aswang': gaba},
    );

    final result = const SuroyKapreSkillRuntime(
      rules: SuroyDulaPveCombatRules(),
    ).useHampas(
      attacker: kapre,
      pveState: state,
      targetId: 'gaba_aswang',
    );

    expect(result.applied, isTrue);
    expect(result.damageByEnemyId['gaba_aswang'], 32);
    expect(result.pveState.enemies['gaba_aswang']!.hp, 18);
  });

  test('M76.23 GABA can target and damage allied Kapre', () {
    const enemy = SuroyPveEnemy(
      runtimeId: 'gaba_aswang',
      waveId: 'w',
      being: SuroyGabaBeingKind.aswang,
      modifiers: <SuroyGabaModifier>{},
      hex: 14,
      maxHp: 50,
      hp: 50,
    );
    const state = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{'gaba_aswang': enemy},
    );

    final result = const SuroyPveEnemyTurnEngine(
      rules: SuroyDulaPveCombatRules(),
    ).resolveAgainstTargets(
      state: state,
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(
          runtimeId: 'ally_kapre::upper',
          damageRecipientId: 'ally_kapre',
          hex: 15,
          hp: 80,
        ),
      ],
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
    );

    expect(result.actions, hasLength(1));
    expect(result.actions.single.kind, SuroyPveEnemyTurnKind.attack);
    expect(result.actions.single.targetBeingId, 'ally_kapre');
    expect(result.totalPlayerDamage, greaterThan(0));
  });

  test('M76.23 screen wires exact active rules and allied-AI attack only in endgame', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('SuroyPveEnemyTurnEngine(\n      rules: _activePveCombatRules,'),
    );
    expect(source, contains('if (_isEndgameCombat) {'));
    expect(source, contains('_activeKapreSkillRuntime.useHampas('));
    expect(source, contains("'kapre_heavy_strike'"));
    expect(source, contains('_alliedAiAttackPulseByBeingId'));
    expect(
      source,
      contains('KAPRE is allied AI and cannot receive player commands.'),
    );
  });
}
