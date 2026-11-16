import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M43 Kalmot gains +8 only against an already wounded GABA Being', () {
    const aswang = SuroyPlayerBeing(
      runtimeId: 'aswang',
      kind: SuroyPlayerBeingKind.aswang,
      hex: 0,
      maxHp: 50,
      hp: 50,
      attackDamage: 36,
      attackRange: 1,
    );
    const directive = SuroyObjectivePressureDirective(
      waveId: 'm43.kalmot',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(being: SuroyGabaBeingKind.kapre, count: 1),
      ],
    );
    final spawn = const SuroyPveRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[1],
      seed: 1,
    );
    final enemy = spawn.spawned.single;
    final wounded = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{
        enemy.runtimeId: enemy.copyWith(hp: enemy.maxHp - 1),
      },
      waves: spawn.state.waves,
      completedWaveIds: spawn.state.completedWaveIds,
      nextRuntimeOrdinal: spawn.state.nextRuntimeOrdinal,
    );

    final freshResult = const SuroyPlayerBeingCombatRuntime().attack(
      attacker: aswang,
      pveState: spawn.state,
      targetId: enemy.runtimeId,
      aswangAmoyDugoAffinityActive: true,
    );
    expect(freshResult.amoyDugoBonusApplied, 0);

    final woundedResult = const SuroyPlayerBeingCombatRuntime().attack(
      attacker: aswang,
      pveState: wounded,
      targetId: enemy.runtimeId,
      aswangAmoyDugoAffinityActive: true,
    );
    expect(woundedResult.amoyDugoBonusApplied, 8);
    expect(woundedResult.message, contains('AMOY DUGO +8'));
  });
}
