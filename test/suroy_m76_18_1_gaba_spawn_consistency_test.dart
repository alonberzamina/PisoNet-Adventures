import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_story_gaba_spawn_runtime.dart';

void main() {
  test('M76.18.1 Story spawn gateway manifests every spawned enemy at 20 percent', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'm76_18_1',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(
          being: SuroyGabaBeingKind.duwende,
          count: 1,
        ),
        SuroyGabaWaveEntry(
          being: SuroyGabaBeingKind.kapre,
          count: 1,
        ),
      ],
    );

    final result = const SuroyStoryGabaSpawnRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[0, 29],
      seed: 76181,
    );

    expect(result.spawned, hasLength(2));

    final duwende = result.spawned.firstWhere(
      (enemy) => enemy.being == SuroyGabaBeingKind.duwende,
    );
    final kapre = result.spawned.firstWhere(
      (enemy) => enemy.being == SuroyGabaBeingKind.kapre,
    );

    expect(duwende.hp, 6);
    expect(duwende.maxHp, 6);
    expect(kapre.hp, 16);
    expect(kapre.maxHp, 16);

    expect(result.state.enemies[duwende.runtimeId]!.hp, 6);
    expect(result.state.enemies[kapre.runtimeId]!.hp, 16);
  });

  test('M76.18.1 endgame QA and live Story routes use the same gateway', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains("import '../pve/domain/suroy_story_gaba_spawn_runtime.dart';"),
    );

    // QA seeding + live Story endgame pressure.
    expect(
      'SuroyStoryGabaSpawnRuntime().applyDirective'
          .allMatches(source)
          .length,
      2,
    );

    // The only bare base-runtime use retained in this screen is the explicit
    // non-endgame fallback. Story/endgame routes must not manually reapply the
    // manifestation policy after spawning.
    expect(
      'SuroyStoryGabaManifestation().applyToSpawned'
          .allMatches(source)
          .length,
      0,
    );
    expect(
      'SuroyPveRuntime().applyDirective'.allMatches(source).length,
      1,
    );
  });

  test('M76.18.1 boss reveal QA remains reveal-only and does not invent a spawn', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('if (seed.bossRevealed)'));
    expect(
      source,
      contains('SuroyBook1EndgameDavaoProfile.hiddenBossHex'),
    );
    expect(
      source,
      contains('SuroyBook1EndgameBiringanProfile.hiddenBossHex'),
    );

    // There is still no direct SuroyPveEnemy construction in the screen.
    expect(source, isNot(contains('SuroyPveEnemy(')));
  });
}
