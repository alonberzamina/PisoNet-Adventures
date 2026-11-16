import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M43 Tik-tik combines +8 Amoy Dugo damage with separate +8 HP heal', () {
    const aswang = SuroyPlayerBeing(
      runtimeId: 'aswang',
      kind: SuroyPlayerBeingKind.aswang,
      hex: 0,
      maxHp: 50,
      hp: 30,
      attackDamage: 36,
      attackRange: 1,
    );
    const party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{'aswang': aswang},
    );
    const directive = SuroyObjectivePressureDirective(
      waveId: 'm43.tiktik',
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

    final result = const SuroyAswangSkillRuntime().useTikTik(
      attacker: aswang,
      partyState: party,
      pveState: wounded,
      targetId: enemy.runtimeId,
      amoyDugoAffinityActive: true,
    );

    expect(result.applied, isTrue);
    expect(result.damageApplied, 35);
    expect(result.amoyDugoBonusApplied, 8);
    expect(result.healingApplied, 8);
    expect(result.partyState.beings['aswang']!.hp, 38);
  });
}
