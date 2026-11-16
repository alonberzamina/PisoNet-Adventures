import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
void main() {
  test('M77.36C boss damage does not mutate ordinary GABA identity', () {
    const enemy = SuroyPveEnemy(runtimeId:'gaba_1',waveId:'wave',being:SuroyGabaBeingKind.aswang,modifiers:<SuroyGabaModifier>{},hex:2,maxHp:50,hp:50);
    var state = const SuroyPveRuntimeState(enemies:<String,SuroyPveEnemy>{'gaba_1':enemy});
    state = const SuroyPveRuntime().spawnBook1Boss(state:state,boss:SuroyBook1EndgameBoss.manananggal,hex:28,maxHp:70);
    state = const SuroyPveRuntime().damageBook1Boss(state:state,runtimeId:'book1_boss_manananggal',damage:28);
    expect(state.enemies['gaba_1']!.hp,50);
    expect(state.enemies['gaba_1']!.being,SuroyGabaBeingKind.aswang);
    expect(state.book1Bosses['book1_boss_manananggal']!.hp,42);
    expect(SuroyGabaBeingKind.values.map((kind)=>kind.name),isNot(contains('manananggal')));
  });
  test('M77.36C lethal boss damage removes boss from active boss targets', () {
    var state = const SuroyPveRuntime().spawnBook1Boss(state:const SuroyPveRuntimeState(),boss:SuroyBook1EndgameBoss.manananggal,hex:28,maxHp:70);
    state = const SuroyPveRuntime().damageBook1Boss(state:state,runtimeId:'book1_boss_manananggal',damage:999);
    expect(state.book1Bosses['book1_boss_manananggal']!.hp,0);
    expect(state.book1Bosses['book1_boss_manananggal']!.isDefeated,isTrue);
    expect(state.activeBook1Bosses,isEmpty);
  });
  test('M77.36C pixel court selects, range-checks and damages boss separately', () {
    final source=File('lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart').readAsStringSync();
    expect(source,contains('(_pveState.book1Bosses[visualId]?.isActive ?? false)'));
    expect(source,contains('final bossTarget = targetVisualId == null'));
    expect(source,contains('final hostileTargetHex = target?.hex ?? bossTarget?.hex;'));
    expect(source,contains('damageBook1Boss('));
    expect(source,contains('_controlledAttackPulseByBeingId[attackerId]'));
    expect(source,isNot(contains('SuroyGabaBeingKind.manananggal')));
  });
}