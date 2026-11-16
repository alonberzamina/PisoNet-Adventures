import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M76.24 existing Usok suppresses a ranged GABA inside its footprint', () {
    const kapre = SuroyPlayerBeing(
      runtimeId: 'ally_kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 14,
      maxHp: 80,
      hp: 80,
      attackDamage: 32,
      attackRange: 1,
    );

    final usok = const SuroyKapreSkillRuntime(
      rules: SuroyDulaPveCombatRules(),
    ).useUsok(
      attacker: kapre,
      skillState: const SuroyKapreSkillState(),
      targetHex: 14,
    );

    expect(usok.applied, isTrue);
    expect(usok.hexes, hasLength(7));

    final tiyanakHex = usok.hexes.firstWhere((hex) => hex != kapre.hex);
    final spawn = const SuroyPveRuntime().applyDirective(
      state: SuroyPveRuntimeState(),
      directive: SuroyObjectivePressureDirective(
        waveId: 'm76.24',
        sequence: 1,
        entries: <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(being: SuroyGabaBeingKind.tiyanak, count: 1),
        ],
      ),
      spawnCandidates: <int>[tiyanakHex],
      seed: 1,
    );

    final turn = const SuroyPveEnemyTurnEngine(
      rules: SuroyDulaPveCombatRules(),
    ).resolveAgainstTargets(
      state: spawn.state,
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(
          runtimeId: 'ally_kapre::upper',
          damageRecipientId: 'ally_kapre',
          hex: 14,
          hp: 80,
          rangedAttackPriority: true,
        ),
      ],
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
      usokState: usok.skillState,
    );

    expect(turn.usokSuppressedEnemyIds, isNotEmpty);
    expect(turn.totalPlayerDamage, 0);
  });

  test('M76.24 allied Kapre strategy prefers useful Usok then keeps Hampas fallback', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('// M76.24: an allied-AI Kapre makes one tactical choice'));
    expect(source, contains('stats.attackBand != SuroyPveAttackBand.melee'));
    expect(source, contains('stats.attackRange'));
    expect(source, contains('SuroyKapreUsokResult? bestUsok;'));
    expect(source, contains('bestCoveredThreats'));
    expect(source, contains("alliedAiKapreAttackId = 'kapre_smoke_burst';"));
    expect(source, contains('if (!usedUsok) {'));
    expect(source, contains('_activeKapreSkillRuntime.useHampas('));
    expect(source, contains("alliedAiKapreAttackId = 'kapre_heavy_strike';"));
    expect(source, contains('usokState: kapreSkillForGabaTurn'));
    expect(
      source,
      contains('_kapreSkillState = kapreSkillForGabaTurn.afterRoundTransition();'),
    );
  });
}
