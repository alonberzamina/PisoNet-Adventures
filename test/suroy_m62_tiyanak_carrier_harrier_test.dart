import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_gaba_tactical_runtime.dart';

void main() {
  test('M62 Tiyanak prioritizes carrier', () {
    const enemy = SuroyPveEnemy(runtimeId:'tiyanak',waveId:'w',being:SuroyGabaBeingKind.tiyanak,modifiers:<SuroyGabaModifier>{},hex:0,maxHp:35,hp:35);
    final tactics = const SuroyReplayGabaTacticalRuntime().build(
      enemies:const <SuroyPveEnemy>[enemy],
      targets:const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId:'other',hex:2,hp:20),
        SuroyPveEnemyTarget(runtimeId:'carrier',hex:12,hp:50),
      ],
      carrierBeingId:'carrier',
    );
    expect(tactics.preferredTargetByEnemy['tiyanak'],'carrier');
  });
}
