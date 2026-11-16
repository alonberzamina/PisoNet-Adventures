import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_gaba_tactical_runtime.dart';

void main() {
  test('M62 Tikbalang gets two-step charger intent', () {
    const enemy = SuroyPveEnemy(runtimeId:'tik',waveId:'w',being:SuroyGabaBeingKind.tikbalang,modifiers:<SuroyGabaModifier>{},hex:0,maxHp:60,hp:60);
    final tactics = const SuroyReplayGabaTacticalRuntime().build(
      enemies:const <SuroyPveEnemy>[enemy],
      targets:const <SuroyPveEnemyTarget>[SuroyPveEnemyTarget(runtimeId:'ally',hex:10,hp:50)],
    );
    expect(tactics.maxMoveStepsByEnemy['tik'],2);
  });
}
