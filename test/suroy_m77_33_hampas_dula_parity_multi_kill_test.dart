import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M77.33 Hampas footprint mirrors frozen-Dula exact adjacency everywhere', () {
    const runtime = SuroyKapreSkillRuntime();

    for (var origin = 0; origin < SuroyHexRules.hexCount; origin++) {
      for (var target = 0; target < SuroyHexRules.hexCount; target++) {
        final expected = SuroyHexRules.adjacentHexes(origin).contains(target)
            ? <int>{
                target,
                ...SuroyHexRules.adjacentHexes(origin)
                    .intersection(SuroyHexRules.adjacentHexes(target)),
              }
            : <int>{};

        expect(
          runtime.hampasAffectedHexes(
            kapreHex: origin,
            targetHex: target,
          ),
          expected,
          reason: 'Hampas mismatch for origin=$origin target=$target',
        );
      }
    }
  });

  test('M77.33 one Hampas preserves multiple deaths and one survivor', () {
    const kapre = SuroyPlayerBeing(
      runtimeId: 'kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 3,
      maxHp: 80,
      hp: 80,
      attackDamage: 32,
      attackRange: 1,
    );

    const state = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{
        'kill_a': SuroyPveEnemy(
          runtimeId: 'kill_a',
          waveId: 'w',
          being: SuroyGabaBeingKind.duwende,
          modifiers: <SuroyGabaModifier>{},
          hex: 2,
          maxHp: 20,
          hp: 20,
        ),
        'kill_b': SuroyPveEnemy(
          runtimeId: 'kill_b',
          waveId: 'w',
          being: SuroyGabaBeingKind.aswang,
          modifiers: <SuroyGabaModifier>{},
          hex: 5,
          maxHp: 32,
          hp: 32,
        ),
        'survive': SuroyPveEnemy(
          runtimeId: 'survive',
          waveId: 'w',
          being: SuroyGabaBeingKind.tikbalang,
          modifiers: <SuroyGabaModifier>{},
          hex: 10,
          maxHp: 70,
          hp: 70,
        ),
        'outside': SuroyPveEnemy(
          runtimeId: 'outside',
          waveId: 'w',
          being: SuroyGabaBeingKind.sirena,
          modifiers: <SuroyGabaModifier>{},
          hex: 6,
          maxHp: 60,
          hp: 60,
        ),
      },
    );

    final result = const SuroyKapreSkillRuntime().useHampas(
      attacker: kapre,
      pveState: state,
      targetId: 'kill_b',
    );

    expect(result.applied, isTrue);
    expect(result.affectedHexes, <int>{2, 5, 10});
    expect(
      result.damageByEnemyId.keys.toSet(),
      <String>{'kill_a', 'kill_b', 'survive'},
    );

    expect(result.pveState.enemies['kill_a']!.hp, 0);
    expect(result.pveState.enemies['kill_a']!.isDefeated, isTrue);
    expect(result.pveState.enemies['kill_b']!.hp, 0);
    expect(result.pveState.enemies['kill_b']!.isDefeated, isTrue);

    expect(result.pveState.enemies['survive']!.hp, 38);
    expect(result.pveState.enemies['survive']!.isActive, isTrue);

    expect(result.pveState.enemies['outside']!.hp, 60);
    expect(result.pveState.enemies['outside']!.isActive, isTrue);

    expect(
      result.pveState.activeEnemies.map((e) => e.runtimeId).toSet(),
      containsAll(<String>{'survive', 'outside'}),
    );
    expect(
      result.pveState.activeEnemies.map((e) => e.runtimeId).toSet(),
      isNot(contains('kill_a')),
    );
    expect(
      result.pveState.activeEnemies.map((e) => e.runtimeId).toSet(),
      isNot(contains('kill_b')),
    );
  });

  test('M77.33 every defeated runtime id remains eligible for its own death snapshot', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();

    expect(screen, contains('defeatedGabaInstanceIds: <String>{'));
    expect(screen, contains('for (final enemy in _pveState.enemies.values)'));
    expect(
      screen,
      contains('if (enemy.isDefeated || enemy.hp <= 0) enemy.runtimeId'),
    );

    // The copied Dula death presentation is keyed per runtime id, so two
    // simultaneous kills cannot overwrite each other in a single global slot.
    expect(
      court,
      contains(
        'final Map<String, SuroyPixelCourtVisualBeing> _defeatedPresentation',
      ),
    );
    expect(court, contains('_defeatedPresentation[id] = SuroyPixelCourtVisualBeing('));
    expect(court, contains('_defeatedPresentationTimers[id] ='));
    expect(court, contains('defeatOnMount: true,'));
    expect(court, contains('Timer(const Duration(milliseconds: 1550)'));
  });
}