import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M62 default directives preserve normal enemy turn path', () {
    const enemy=SuroyPveEnemy(runtimeId:'gaba',waveId:'w',being:SuroyGabaBeingKind.aswang,modifiers:<SuroyGabaModifier>{},hex:0,maxHp:50,hp:50);
    const state=SuroyPveRuntimeState(enemies:<String,SuroyPveEnemy>{'gaba':enemy});
    final result=const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state:state,
      targets:const <SuroyPveEnemyTarget>[SuroyPveEnemyTarget(runtimeId:'ally',hex:10,hp:50)],
      accessibleHexes:List<int>.generate(30,(index)=>index),
    );
    expect(result.actions,isNotEmpty);
  });
}
