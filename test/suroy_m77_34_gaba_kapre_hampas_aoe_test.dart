import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  const kapre = SuroyPveEnemy(
    runtimeId: 'gaba_kapre',
    waveId: 'boss',
    being: SuroyGabaBeingKind.kapre,
    modifiers: <SuroyGabaModifier>{},
    hex: 3,
    maxHp: 80,
    hp: 80,
  );

  test('M77.34.2 GABA Kapre chooses Hampas primary that hits most allies', () {
    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: const SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{'gaba_kapre': kapre},
      ),
      targets: const <SuroyPveEnemyTarget>[
        // Deliberately sort a weak single target first lexically.
        SuroyPveEnemyTarget(runtimeId: 'a_outlier', hex: 4, hp: 60),
        SuroyPveEnemyTarget(runtimeId: 'b', hex: 2, hp: 60),
        SuroyPveEnemyTarget(runtimeId: 'c', hex: 5, hp: 60),
        SuroyPveEnemyTarget(runtimeId: 'd', hex: 10, hp: 60),
      ],
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
    );

    final attacks = result.actions
        .where((a) => a.kind == SuroyPveEnemyTurnKind.attack)
        .toList();

    expect(attacks.length, 3);
    expect(
      attacks.map((a) => a.targetBeingId).toSet(),
      <String>{'b', 'c', 'd'},
    );
    expect(attacks.every((a) => a.damage == 20), isTrue);
    expect(attacks.every((a) => a.attackId == 'kapre_heavy_strike'), isTrue);
    expect(result.damageByBeingId['a_outlier'], isNull);
  });

  test('M77.34.2 Hampas damages one shared-HP split Being only once', () {
    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: const SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{'gaba_kapre': kapre},
      ),
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(
          runtimeId: 'mana::upper',
          damageRecipientId: 'mana',
          hex: 5,
          hp: 60,
        ),
        SuroyPveEnemyTarget(
          runtimeId: 'mana::lower',
          damageRecipientId: 'mana',
          hex: 2,
          hp: 60,
          damageMultiplierPercent: 150,
        ),
      ],
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
    );

    final attacks = result.actions
        .where((a) => a.kind == SuroyPveEnemyTurnKind.attack)
        .toList();

    expect(attacks.length, 1);
    expect(attacks.single.targetBeingId, 'mana');
    expect(attacks.single.damage, 30);
    expect(attacks.single.attackId, 'kapre_heavy_strike');
    expect(result.damageByBeingId, <String, int>{'mana': 30});
  });

  test('M77.34 Story presentation routes canonical GABA AOE attack id', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('final attackId = action.attackId ??'));
    expect(source, contains('_gabaAttackIdById[action.enemyId] = attackId;'));
  });
}