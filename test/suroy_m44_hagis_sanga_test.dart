import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_state.dart';

void main() {
  test('M44 Hagis-Sanga deals 20 at Range 2 with no forced movement', () {
    const tikbalang = SuroyPlayerBeing(
      runtimeId: 'tik',
      kind: SuroyPlayerBeingKind.tikbalang,
      hex: 0,
      maxHp: 60,
      hp: 60,
      attackDamage: 28,
      attackRange: 1,
    );
    const directive = SuroyObjectivePressureDirective(
      waveId: 'm44.hagis',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(being: SuroyGabaBeingKind.kapre, count: 1),
      ],
    );
    final spawn = const SuroyPveRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[4],
      seed: 1,
    );
    final enemy = spawn.spawned.single;

    final result = const SuroyTikbalangSkillRuntime().useHagisSanga(
      attacker: tikbalang,
      pveState: spawn.state,
      skillState: const SuroyTikbalangSkillState(),
      targetId: enemy.runtimeId,
    );

    expect(result.applied, isTrue);
    expect(result.damageApplied, 20);
    expect(result.pveState.enemies[enemy.runtimeId]!.hex, enemy.hex);
    expect(result.message, contains('No forced movement'));
  });
}
