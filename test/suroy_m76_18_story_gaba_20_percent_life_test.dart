import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_story_gaba_manifestation.dart';

void main() {
  test('M76.18 Story GABA life is 20 percent of canonical base HP', () {
    const policy = SuroyStoryGabaManifestation();

    expect(policy.manifestedMaxHp(30), 6);
    expect(policy.manifestedMaxHp(50), 10);
    expect(policy.manifestedMaxHp(35), 7);
    expect(policy.manifestedMaxHp(60), 12);
    expect(policy.manifestedMaxHp(45), 9);
    expect(policy.manifestedMaxHp(80), 16);
  });

  test('M76.18 only rewrites newly spawned GABA', () {
    const policy = SuroyStoryGabaManifestation();

    const oldEnemy = SuroyPveEnemy(
      runtimeId: 'old',
      waveId: 'wave0',
      being: SuroyGabaBeingKind.aswang,
      modifiers: <SuroyGabaModifier>{},
      hex: 0,
      maxHp: 50,
      hp: 25,
    );
    const freshEnemy = SuroyPveEnemy(
      runtimeId: 'fresh',
      waveId: 'wave1',
      being: SuroyGabaBeingKind.kapre,
      modifiers: <SuroyGabaModifier>{},
      hex: 29,
      maxHp: 80,
      hp: 80,
    );

    const state = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{
        'old': oldEnemy,
        'fresh': freshEnemy,
      },
      nextRuntimeOrdinal: 3,
    );

    final next = policy.applyToSpawned(
      state: state,
      spawnedRuntimeIds: const <String>['fresh'],
    );

    expect(next.enemies['old']!.maxHp, 50);
    expect(next.enemies['old']!.hp, 25);
    expect(next.enemies['fresh']!.maxHp, 16);
    expect(next.enemies['fresh']!.hp, 16);
    expect(next.nextRuntimeOrdinal, 3);
  });

  test('M76.18 Story pressure reaches the policy through the spawn gateway', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final gateway = File(
      'lib/features/suroy/pve/domain/suroy_story_gaba_spawn_runtime.dart',
    ).readAsStringSync();

    expect(
      screen,
      contains("import '../pve/domain/suroy_story_gaba_spawn_runtime.dart';"),
    );

    // QA seeding and live Story endgame pressure both use the same gateway.
    expect(
      'SuroyStoryGabaSpawnRuntime().applyDirective'
          .allMatches(screen)
          .length,
      2,
    );

    // The gateway itself owns application of the M76.18 manifestation policy.
    expect(
      gateway,
      contains("import 'suroy_story_gaba_manifestation.dart';"),
    );
    expect(
      gateway,
      contains('manifestation.applyToSpawned'),
    );

    // Non-endgame Suroy keeps the original shared runtime path.
    expect(
      'SuroyPveRuntime().applyDirective'.allMatches(screen).length,
      1,
    );
  });
}
