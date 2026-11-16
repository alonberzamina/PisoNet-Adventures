import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_state.dart';

void main() {
  test('M44 Ikot-Ikot applies zero-damage Paikot and follows R+2 reuse', () {
    const tikbalang = SuroyPlayerBeing(
      runtimeId: 'tik',
      kind: SuroyPlayerBeingKind.tikbalang,
      hex: 4,
      maxHp: 60,
      hp: 60,
      attackDamage: 28,
      attackRange: 1,
    );
    const directive = SuroyObjectivePressureDirective(
      waveId: 'm44.ikot',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(being: SuroyGabaBeingKind.duwende, count: 2),
      ],
    );
    final spawn = const SuroyPveRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[5, 8],
      seed: 1,
    );
    final center = spawn.spawned.first;

    final result = const SuroyTikbalangSkillRuntime().useIkotIkot(
      attacker: tikbalang,
      pveState: spawn.state,
      skillState: const SuroyTikbalangSkillState(),
      targetId: center.runtimeId,
      round: 4,
    );

    expect(result.applied, isTrue);
    expect(result.affectedEnemyIds, isNotEmpty);
    expect(result.skillState.isIkotIkotOnCooldown('tik', 5), isTrue);
    expect(result.skillState.isIkotIkotOnCooldown('tik', 6), isFalse);
    for (final enemy in spawn.spawned) {
      expect(
        spawn.state.enemies[enemy.runtimeId]!.hp,
        enemy.hp,
      );
    }
  });
}
