import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M77.36B Book 1 boss coexists with ordinary GABA without enum pollution', () {
    const ordinary = SuroyPveEnemy(
      runtimeId: 'gaba_wave_1',
      waveId: 'wave',
      being: SuroyGabaBeingKind.aswang,
      modifiers: <SuroyGabaModifier>{},
      hex: 3,
      maxHp: 50,
      hp: 50,
    );

    const initial = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{'gaba_wave_1': ordinary},
    );

    final state = const SuroyPveRuntime().spawnBook1Boss(
      state: initial,
      boss: SuroyBook1EndgameBoss.manananggal,
      hex: 28,
      maxHp: 70,
    );

    expect(state.enemies.keys, <String>{'gaba_wave_1'});
    expect(state.activeEnemies.single.being, SuroyGabaBeingKind.aswang);
    expect(state.activeBook1Bosses, hasLength(1));
    expect(
      state.activeBook1Bosses.single.boss,
      SuroyBook1EndgameBoss.manananggal,
    );
    expect(state.activeBook1Bosses.single.hex, 28);
    expect(
      SuroyGabaBeingKind.values.map((kind) => kind.name),
      isNot(contains('manananggal')),
    );
  });

  test('M77.36B boss damage reaches zero HP and becomes defeated', () {
    final spawned = const SuroyPveRuntime().spawnBook1Boss(
      state: const SuroyPveRuntimeState(),
      boss: SuroyBook1EndgameBoss.manananggal,
      hex: 28,
      maxHp: 70,
    );

    final damaged = const SuroyPveRuntime().damageBook1Boss(
      state: spawned,
      runtimeId: 'book1_boss_manananggal',
      damage: 70,
    );

    final boss = damaged.book1Bosses['book1_boss_manananggal']!;
    expect(boss.hp, 0);
    expect(boss.isDefeated, isTrue);
    expect(damaged.activeBook1Bosses, isEmpty);
  });

  test('M77.36B QA reveal spawns and presents Biringan boss separately', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains(
        'SuroyBook1EndgameAuthoredRuntimeSeed.biringanManananggalBoss',
      ),
    );
    expect(
      source,
      contains('SuroyBook1EndgameBiringanProfile.hiddenBossHex'),
    );
    expect(source, contains('SuroyBook1BiringanManananggalProgression().spawn('));
    final progression = File('lib/features/suroy/pve/domain/suroy_book1_biringan_manananggal_progression.dart').readAsStringSync();
    expect(progression, contains('spawnBook1Boss('));
    expect(source, contains('for (final boss in _pveState.activeBook1Bosses)'));
    expect(source, contains('for (final boss in _pveState.book1Bosses.values)'));
    expect(source, isNot(contains('SuroyGabaBeingKind.manananggal')));
  });
}