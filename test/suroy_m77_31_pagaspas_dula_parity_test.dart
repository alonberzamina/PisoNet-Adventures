import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  const runtime = SuroyManananggalSkillRuntime();

  SuroyPlayerBeing attackerAt(int hex) => SuroyPlayerBeing(
        runtimeId: 'mana_$hex',
        kind: SuroyPlayerBeingKind.manananggal,
        hex: hex,
        maxHp: 45,
        hp: 45,
        attackDamage: 20,
        attackRange: 1,
      );

  test('M77.31 Suroy Court adjacency remains identical to frozen Dula', () {
    expect(SuroyHexRules.hexCount, HexEngagementRules.hexCount);
    for (var hex = 0; hex < SuroyHexRules.hexCount; hex++) {
      expect(
        SuroyHexRules.adjacentHexes(hex),
        HexEngagementRules.adjacentHexes(hex),
        reason: 'hex=$hex',
      );
    }
  });

  test('M77.31 Pagaspas footprint mirrors frozen Dula on every Court hex', () {
    for (var hex = 0; hex < SuroyHexRules.hexCount; hex++) {
      final attacker = attackerAt(hex);
      final result = runtime.usePagaspas(
        attacker: attacker,
        pveState: const SuroyPveRuntimeState(),
        skillState: const SuroyManananggalSkillState(),
        round: 1,
        // Deliberately restrict movement accessibility. Dula combat AOE
        // geometry must still be self + every valid adjacent Court hex.
        accessibleHexes: <int>[hex],
        alliedOccupiedHexes: attacker.occupiedHexes,
      );

      final expected = <int>{
        hex,
        ...HexEngagementRules.adjacentHexes(hex),
      };
      expect(result.applied, isTrue, reason: 'hex=$hex');
      expect(
        result.dispersion.affectedHexes,
        expected,
        reason: 'hex=$hex',
      );
    }
  });

  test('M77.31 edge Pagaspas clips naturally to valid Court neighbors', () {
    const edgeHex = 0;
    final attacker = attackerAt(edgeHex);
    final result = runtime.usePagaspas(
      attacker: attacker,
      pveState: const SuroyPveRuntimeState(),
      skillState: const SuroyManananggalSkillState(),
      round: 1,
      accessibleHexes: const <int>[edgeHex],
      alliedOccupiedHexes: attacker.occupiedHexes,
    );

    expect(
      result.dispersion.affectedHexes,
      <int>{edgeHex, ...HexEngagementRules.adjacentHexes(edgeHex)},
    );
    expect(result.dispersion.affectedHexes.every(SuroyHexRules.isValidHex), isTrue);
  });
}