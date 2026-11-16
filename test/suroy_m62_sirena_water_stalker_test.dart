import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_gaba_tactical_runtime.dart';

void main() {
  test('M62 Sirena receives Water movement goal', () {
    const enemy = SuroyPveEnemy(runtimeId:'sirena',waveId:'w',being:SuroyGabaBeingKind.sirena,modifiers:<SuroyGabaModifier>{},hex:0,maxHp:45,hp:45);
    final tactics = const SuroyReplayGabaTacticalRuntime().build(enemies:const <SuroyPveEnemy>[enemy],targets:const <SuroyPveEnemyTarget>[],activeWaterHexes:<int>{7});
    expect(tactics.moveGoalHexByEnemy['sirena'],isNotNull);
  });
}
