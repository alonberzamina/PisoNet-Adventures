import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_biringan_boss_pursuit_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_combatant.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M77.36G.3 applyMove updates only authored boss hex', () {
    const boss = SuroyBook1BossCombatant(
      runtimeId: 'boss_manananggal',
      boss: SuroyBook1EndgameBoss.manananggal,
      hex: 28,
      maxHp: 70,
      hp: 70,
    );
    final state = const SuroyPveRuntime().spawnBook1Boss(
      state: const SuroyPveRuntimeState(),
      boss: boss.boss,
      hex: boss.hex,
      maxHp: boss.maxHp,
    );
    final actual = state.activeBook1Bosses.single;
    final moved = const SuroyBook1BiringanBossPursuitRuntime().applyMove(
      state: state,
      runtimeId: actual.runtimeId,
      destinationHex: 26,
    );

    expect(moved.book1Bosses[actual.runtimeId]!.hex, 26);
    expect(moved.book1Bosses[actual.runtimeId]!.hp, actual.hp);
    expect(moved.enemies, state.enemies);
  });

  test('M77.36G.3 Story wires NONE to pursuit before generic GABA', () {
    final story = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      story,
      contains('SuroyBook1BiringanBossPursuitRuntime().resolve'),
    );
    expect(
      story,
      contains('SuroyBook1BiringanBossPursuitRuntime().applyMove'),
    );
    expect(story, contains('bossMoveRuntimeId'));
    expect(story, contains('_gabaMoveFromHexById[bossMoveRuntimeId]'));
    expect(story, contains('_gabaMoveSerialById[bossMoveRuntimeId]'));
  });

  test('M77.36G.3 boss visual consumes normal move presentation bridge', () {
    final story = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    final bossVisual = RegExp(
      r'for \(final boss in _pveState\.activeBook1Bosses\)[\s\S]*?'
      r'instanceId: boss\.runtimeId,[\s\S]*?'
      r'moveSerial:[\s\S]*?_gabaMoveSerialById\[boss\.runtimeId\][\s\S]*?'
      r'moveFromHex:[\s\S]*?_gabaMoveFromHexById\[boss\.runtimeId\]',
    );
    expect(bossVisual.hasMatch(story), isTrue);
  });

  test('M77.36G.3 architecture remains outside generic GABA identity', () {
    final pursuit = File(
      'lib/features/suroy/pve/domain/'
      'suroy_book1_biringan_boss_pursuit_runtime.dart',
    ).readAsStringSync();
    final engine = File(
      'lib/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart',
    ).readAsStringSync();

    expect(pursuit, isNot(contains('SuroyGabaBeingKind')));
    expect(pursuit, isNot(contains('SuroyPveEnemyTurnEngine')));
    expect(engine, isNot(contains('SuroyGabaBeingKind.manananggal')));
  });
}
