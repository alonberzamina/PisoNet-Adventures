import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_biringan_boss_action_policy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_combatant.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_normal_attack_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

SuroyPlayerBeing ally(
  String id,
  SuroyPlayerBeingKind kind,
  int hex, {
  int? secondaryHex,
  int hp = 100,
}) =>
    SuroyPlayerBeing(
      runtimeId: id,
      kind: kind,
      hex: hex,
      secondaryHex: secondaryHex,
      maxHp: 100,
      hp: hp,
      attackDamage: 20,
      attackRange: 1,
    );

void main() {
  const policy = SuroyBook1BiringanBossActionPolicy();
  const runtime = SuroyBook1BossNormalAttackRuntime();
  const boss = SuroyBook1BossCombatant(
    runtimeId: 'book1_boss_manananggal',
    boss: SuroyBook1EndgameBoss.manananggal,
    hex: 28,
    maxHp: 70,
    hp: 70,
  );

  test('M77.36F.2 fallback applies shared-identity HP damage', () {
    final adjacent = SuroyHexRules.adjacentHexes(boss.hex).toList()..sort();
    final cooldown = const SuroyBook1BossSkillState().usePagaspas(
      runtimeId: boss.runtimeId,
      round: 2,
    );
    final party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        'a': ally('a', SuroyPlayerBeingKind.aswang, adjacent.first),
      },
    );
    final decision = policy.choose(
      boss: boss,
      skillState: cooldown,
      round: 3,
      partyState: party,
    );
    final result = runtime.resolve(
      decision: decision,
      partyState: party,
    );

    expect(result.applied, isTrue);
    expect(result.targetBeingId, 'a');
    expect(result.damageApplied, greaterThan(0));
    expect(result.partyState.beings['a']!.hp, 100 - result.damageApplied);
    expect(result.attackId, isNotNull);
    expect(result.attackId, isNotEmpty);
  });

  test('M77.36F.2 split body still damages shared Being HP once', () {
    final adjacent = SuroyHexRules.adjacentHexes(boss.hex).toList()..sort();
    final farUpper = List<int>.generate(SuroyHexRules.hexCount, (i) => i)
        .firstWhere(
          (hex) => SuroyHexRules.distance(boss.hex, hex) > 3,
          orElse: () => 0,
        );
    final cooldown = const SuroyBook1BossSkillState().usePagaspas(
      runtimeId: boss.runtimeId,
      round: 2,
    );
    final party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        'split': ally(
          'split',
          SuroyPlayerBeingKind.manananggal,
          farUpper,
          secondaryHex: adjacent.first,
        ),
      },
    );
    final decision = policy.choose(
      boss: boss,
      skillState: cooldown,
      round: 3,
      partyState: party,
    );
    final result = runtime.resolve(
      decision: decision,
      partyState: party,
    );

    expect(result.applied, isTrue);
    expect(result.targetBeingId, 'split');
    expect(result.partyState.beings.length, 1);
    expect(
      result.partyState.beings['split']!.hp,
      100 - result.damageApplied,
    );
  });

  test('M77.36F.2 Story wires fallback before ordinary GABA engine', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final fallbackIndex = source.indexOf(
      'SuroyBook1BossNormalAttackRuntime().resolve',
    );
    final gabaIndex = source.indexOf(
      'final stepResult = SuroyPveEnemyTurnEngine(',
      fallbackIndex,
    );

    expect(fallbackIndex, greaterThanOrEqualTo(0));
    expect(gabaIndex, greaterThan(fallbackIndex));
    expect(source, contains('bossNormalAttackResult'));
    expect(source, contains('bossNormalAttackRuntimeId'));
  });

  test('M77.36F.2 generic enemy engine still has no boss Manananggal', () {
    final source = File(
      'lib/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart',
    ).readAsStringSync();
    expect(source, isNot(contains('SuroyGabaBeingKind.manananggal')));
  });
}
