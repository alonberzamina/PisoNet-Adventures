import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_biringan_boss_action_policy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_combatant.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_contract.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

SuroyPlayerBeing ally(
  String id,
  SuroyPlayerBeingKind kind,
  int hex, {
  int? secondaryHex,
}) =>
    SuroyPlayerBeing(
      runtimeId: id,
      kind: kind,
      hex: hex,
      secondaryHex: secondaryHex,
      maxHp: 100,
      hp: 100,
      attackDamage: 20,
      attackRange: 1,
    );

void main() {
  const policy = SuroyBook1BiringanBossActionPolicy();
  const boss = SuroyBook1BossCombatant(
    runtimeId: 'book1_boss_manananggal',
    boss: SuroyBook1EndgameBoss.manananggal,
    hex: 28,
    maxHp: 70,
    hp: 70,
  );

  test('M77.36F.1 chooses Pagaspas first when footprint has an ally', () {
    final adjacent = SuroyHexRules.adjacentHexes(boss.hex).toList()..sort();
    expect(adjacent, isNotEmpty);
    final decision = policy.choose(
      boss: boss,
      skillState: const SuroyBook1BossSkillState(),
      round: 2,
      partyState: SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{
          'a': ally('a', SuroyPlayerBeingKind.aswang, adjacent.first),
        },
      ),
    );
    expect(decision.kind, SuroyBook1BossActionKind.pagaspas);
  });

  test('M77.36F.1 cooldown falls back to strongest legal existing attack', () {
    final adjacent = SuroyHexRules.adjacentHexes(boss.hex).toList()..sort();
    final state = const SuroyBook1BossSkillState().usePagaspas(
      runtimeId: boss.runtimeId,
      round: 2,
    );
    final decision = policy.choose(
      boss: boss,
      skillState: state,
      round: 3,
      partyState: SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{
          'a': ally('a', SuroyPlayerBeingKind.aswang, adjacent.first),
        },
      ),
    );

    expect(
      decision.kind,
      isIn(<SuroyBook1BossActionKind>[
        SuroyBook1BossActionKind.dagit,
        SuroyBook1BossActionKind.hagupit,
      ]),
    );

    final expected = SuroyManananggalSkillContract.dagitDamage >=
            SuroyManananggalSkillContract.hagupitDamage
        ? SuroyManananggalSkillContract.dagitDamage
        : SuroyManananggalSkillContract.hagupitDamage;
    expect(decision.damage, expected);
  });

  test('M77.36F.1 no Pagaspas target chooses legal normal attack when available', () {
    int? target;
    for (var hex = 0; hex < SuroyHexRules.hexCount; hex++) {
      if (hex == boss.hex ||
          SuroyHexRules.adjacentHexes(boss.hex).contains(hex)) {
        continue;
      }
      final d = SuroyHexRules.distance(boss.hex, hex);
      if (d <= SuroyManananggalSkillContract.hagupitRange ||
          d <= SuroyManananggalSkillContract.dagitRange) {
        target = hex;
        break;
      }
    }

    if (target == null) return;

    final decision = policy.choose(
      boss: boss,
      skillState: const SuroyBook1BossSkillState(),
      round: 2,
      partyState: SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{
          'a': ally('a', SuroyPlayerBeingKind.aswang, target),
        },
      ),
    );
    expect(decision.kind, isNot(SuroyBook1BossActionKind.pagaspas));
    expect(decision.kind, isNot(SuroyBook1BossActionKind.none));
  });

  test('M77.36F.1 split lower body is one shared target with body multiplier', () {
    final adjacent = SuroyHexRules.adjacentHexes(boss.hex).toList()..sort();
    final state = const SuroyBook1BossSkillState().usePagaspas(
      runtimeId: boss.runtimeId,
      round: 2,
    );
    final farUpper = List<int>.generate(SuroyHexRules.hexCount, (i) => i)
        .firstWhere((hex) => SuroyHexRules.distance(boss.hex, hex) >
            SuroyManananggalSkillContract.hagupitRange);

    final decision = policy.choose(
      boss: boss,
      skillState: state,
      round: 3,
      partyState: SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{
          'split': ally(
            'split',
            SuroyPlayerBeingKind.manananggal,
            farUpper,
            secondaryHex: adjacent.first,
          ),
        },
      ),
    );

    expect(decision.targetBeingId, 'split');
    expect(decision.targetHex, adjacent.first);
    expect(decision.damageMultiplierPercent, 150);
  });

  test('M77.36F.1 boss policy remains outside generic GABA engine', () {
    final policySource = File(
      'lib/features/suroy/pve/domain/suroy_book1_biringan_boss_action_policy.dart',
    ).readAsStringSync();
    final engineSource = File(
      'lib/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart',
    ).readAsStringSync();

    expect(policySource, isNot(contains('SuroyGabaBeingKind')));
    expect(policySource, isNot(contains('SuroyPveEnemyTurnEngine')));
    expect(engineSource, isNot(contains('SuroyGabaBeingKind.manananggal')));
  });
}
