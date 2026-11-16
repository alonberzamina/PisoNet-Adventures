import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_gaba_tactical_runtime.dart';

void main() {
  test('M62 Duwende holds control terrain', () {
    const enemy = SuroyPveEnemy(runtimeId:'duwende',waveId:'w',being:SuroyGabaBeingKind.duwende,modifiers:<SuroyGabaModifier>{},hex:5,maxHp:30,hp:30);
    final tactics = const SuroyReplayGabaTacticalRuntime().build(enemies:const <SuroyPveEnemy>[enemy],targets:const <SuroyPveEnemyTarget>[]);
    expect(tactics.holdPositionEnemyIds,contains('duwende'));
  });
}
