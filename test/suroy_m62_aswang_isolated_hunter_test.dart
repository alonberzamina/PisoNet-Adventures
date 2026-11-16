import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_gaba_tactical_runtime.dart';

void main() {
  test('M62 Aswang prefers isolated target', () {
    const enemy = SuroyPveEnemy(runtimeId:'aswang',waveId:'w',being:SuroyGabaBeingKind.aswang,modifiers:<SuroyGabaModifier>{},hex:0,maxHp:50,hp:50);
    const targets = <SuroyPveEnemyTarget>[
      SuroyPveEnemyTarget(runtimeId:'isolated',hex:20,hp:50),
      SuroyPveEnemyTarget(runtimeId:'cluster_a',hex:10,hp:50),
      SuroyPveEnemyTarget(runtimeId:'cluster_b',hex:11,hp:50),
    ];
    final tactics = const SuroyReplayGabaTacticalRuntime().build(enemies:<SuroyPveEnemy>[enemy],targets:targets);
    expect(tactics.preferredTargetByEnemy['aswang'],'isolated');
  });
}
