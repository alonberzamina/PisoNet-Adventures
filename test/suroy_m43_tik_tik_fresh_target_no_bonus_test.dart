import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M43 full-HP GABA target never receives Amoy Dugo bonus', () {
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
      waveId: 'm43.fresh',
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

    final result = const SuroyAswangSkillRuntime().useTikTik(
      attacker: aswang,
      partyState: party,
      pveState: spawn.state,
      targetId: spawn.spawned.single.runtimeId,
      amoyDugoAffinityActive: true,
    );

    expect(result.damageApplied, 27);
    expect(result.amoyDugoBonusApplied, 0);
    expect(result.healingApplied, 8);
  });
}
