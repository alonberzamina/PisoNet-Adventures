import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M38 combat result reports the Being basic attack name', () {
    const attacker = SuroyPlayerBeing(
      runtimeId: 'tiyanak',
      kind: SuroyPlayerBeingKind.tiyanak,
      hex: 0,
      maxHp: 35,
      hp: 35,
      attackDamage: 10,
      attackRange: 2,
    );

    const directive = SuroyObjectivePressureDirective(
      waveId: 'm38.named',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(
          being: SuroyGabaBeingKind.duwende,
          count: 1,
        ),
      ],
    );

    final spawned = const SuroyPveRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[1],
      seed: 1,
    );

    final result = const SuroyPlayerBeingCombatRuntime().attack(
      attacker: attacker,
      pveState: spawned.state,
      targetId: spawned.spawned.single.runtimeId,
    );

    expect(result.attackName, 'Kagat');
  });
}
