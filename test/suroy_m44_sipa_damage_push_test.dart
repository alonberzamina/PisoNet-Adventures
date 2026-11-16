import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_state.dart';

void main() {
  test('M44 Sipa deals 28 and pushes one legal connected hex away', () {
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
      waveId: 'm44.sipa',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(being: SuroyGabaBeingKind.kapre, count: 1),
      ],
    );
    final spawn = const SuroyPveRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[7],
      seed: 1,
    );
    final enemy = spawn.spawned.single;

    final result = const SuroyTikbalangSkillRuntime().useSipa(
      attacker: tikbalang,
      pveState: spawn.state,
      skillState: const SuroyTikbalangSkillState(),
      targetId: enemy.runtimeId,
      accessibleHexes: const <int>[0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      alliedOccupiedHexes: const <int>{4},
    );

    expect(result.applied, isTrue);
    expect(result.damageApplied, 28);
    expect(result.pushDestination, isNotNull);
    expect(
      result.pveState.enemies[enemy.runtimeId]!.hex,
      result.pushDestination,
    );
  });
}
