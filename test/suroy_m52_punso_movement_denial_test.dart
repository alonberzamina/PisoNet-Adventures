import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';

void main() {
  test('M52 Punso denies MOVE on affected GABA next turn without disabling ATTACK', () {
    const duwende = SuroyPlayerBeing(
      runtimeId: 'duwende',
      kind: SuroyPlayerBeingKind.duwende,
      hex: 10,
      maxHp: 30,
      hp: 30,
      attackDamage: 10,
      attackRange: 1,
    );
    const enemy = SuroyPveEnemy(
      runtimeId: 'gaba',
      waveId: 'w',
      being: SuroyGabaBeingKind.aswang,
      modifiers: <SuroyGabaModifier>{},
      hex: 11,
      maxHp: 50,
      hp: 50,
    );

    final result = const SuroyDuwendeSkillRuntime().usePunso(
      attacker: duwende,
      pveState: const SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{'gaba': enemy},
      ),
      statusState: const SuroyPveStatusState(),
      skillState: const SuroyDuwendeSkillState(),
      targetHex: 11,
      round: 1,
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
    );

    expect(result.applied, isTrue);
    expect(result.statusState.movementDisabled('gaba'), isTrue);
    expect(result.statusState.attackDisabled('gaba'), isFalse);
  });
}
