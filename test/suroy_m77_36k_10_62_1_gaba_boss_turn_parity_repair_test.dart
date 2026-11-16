import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_biringan_boss_action_policy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_normal_attack_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_phase_usage.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_gaba_action_budget.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

const ally = SuroyPlayerBeing(
  runtimeId: 'ally',
  kind: SuroyPlayerBeingKind.aswang,
  hex: 11,
  maxHp: 125,
  hp: 125,
  attackDamage: 36,
  attackRange: 1,
);

SuroyBook1BossActionDecision attack(
  SuroyBook1BossActionKind kind,
  int damage,
) =>
    SuroyBook1BossActionDecision(
      kind: kind,
      targetBeingId: ally.runtimeId,
      targetHex: ally.hex,
      damage: damage,
    );

void main() {
  test('a lone boss can attack only once in the shared five-action phase', () {
    final budget = SuroyGabaActionBudget(<String>['boss'], round: 1);
    final usage = SuroyBook1BossPhaseUsage();
    var attacks = 0;

    while (true) {
      final actor = budget.nextActor();
      if (actor == null) break;
      if (usage.activationComplete(actor)) {
        budget.complete(acted: false);
        continue;
      }
      usage.recordAttack(actor);
      attacks++;
      budget.complete(acted: true);
    }

    expect(attacks, 1);
    expect(budget.spent, 1);
    expect(usage.canMove('boss'), isFalse);
    expect(usage.canAttack('boss'), isFalse);
  });

  test('a boss may move once then attack once, never move or attack again', () {
    final budget = SuroyGabaActionBudget(<String>['boss'], round: 1);
    final usage = SuroyBook1BossPhaseUsage();
    var moves = 0;
    var attacks = 0;

    while (true) {
      final actor = budget.nextActor();
      if (actor == null) break;
      if (usage.activationComplete(actor)) {
        budget.complete(acted: false);
      } else if (usage.canMove(actor)) {
        usage.recordMove(actor);
        moves++;
        budget.complete(acted: true);
      } else {
        usage.recordAttack(actor);
        attacks++;
        budget.complete(acted: true);
      }
    }

    expect(moves, 1);
    expect(attacks, 1);
    expect(budget.spent, 2);
    expect(() => usage.recordMove('boss'), throwsStateError);
    expect(() => usage.recordAttack('boss'), throwsStateError);
  });

  test('Manananggal normal attacks consume Tabi-Tabi before shared HP', () {
    final result = const SuroyBook1BossNormalAttackRuntime().resolve(
      decision: attack(SuroyBook1BossActionKind.dagit, 31),
      partyState: const SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{'ally': ally},
        nextOrdinal: 9,
      ),
      shields: const SuroyDuwendeSkillState(
        tabiTabiShieldByBeingId: <String, int>{'ally': 20},
      ),
      attackerHex: 10,
    );

    expect(result.applied, isTrue);
    expect(result.blockedDamage, 20);
    expect(result.damageApplied, 11);
    expect(result.partyState.beings[ally.runtimeId]!.hp, 114);
    expect(result.partyState.nextOrdinal, 9);
    expect(result.shields.shieldFor(ally.runtimeId), 0);
  });

  test('Usok suppresses ranged Hagupit but never melee Dagit', () {
    final usok = const SuroyKapreSkillState().activateUsok(
      sourceRuntimeId: 'kapre',
      centerHex: 10,
      hexes: const <int>{10},
    );
    const party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{'ally': ally},
    );
    final hagupit = const SuroyBook1BossNormalAttackRuntime().resolve(
      decision: attack(SuroyBook1BossActionKind.hagupit, 25),
      partyState: party,
      usokState: usok,
      attackerHex: 10,
    );
    final dagit = const SuroyBook1BossNormalAttackRuntime().resolve(
      decision: attack(SuroyBook1BossActionKind.dagit, 31),
      partyState: party,
      usokState: usok,
      attackerHex: 10,
    );

    expect(hagupit.applied, isFalse);
    expect(hagupit.suppressedByUsok, isTrue);
    expect(hagupit.partyState, same(party));
    expect(dagit.applied, isTrue);
    expect(dagit.suppressedByUsok, isFalse);
    expect(dagit.damageApplied, 31);
  });

  test('lethal Manananggal damage uses canonical defeat status', () {
    final fragile = ally.copyWith(hp: 10);
    final result = const SuroyBook1BossNormalAttackRuntime().resolve(
      decision: attack(SuroyBook1BossActionKind.dagit, 31),
      partyState: SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{'ally': fragile},
        nextOrdinal: 9,
      ),
      attackerHex: 10,
    );

    expect(result.damageApplied, 10);
    expect(result.partyState.beings['ally']!.hp, 0);
    expect(
      result.partyState.beings['ally']!.status,
      SuroyPlayerBeingStatus.defeated,
    );
    expect(result.partyState.nextOrdinal, 9);
  });

  test('live Court gates every authored boss through the phase ledger', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final start = source.indexOf('void _runGabaTurn()');
    final end = source.indexOf(
      '// M77.36K.10.21: physical occupancy',
      start,
    );
    final body = source.substring(start, end);

    expect(body, contains('final bossPhaseUsage = SuroyBook1BossPhaseUsage()'));
    expect(body, contains('bossPhaseUsage.activationComplete'));
    expect(body, contains('bossPhaseUsage.recordMove'));
    expect(body, contains('bossPhaseUsage.recordAttack'));
    expect(body, contains('shields: nextDuwendeSkillState'));
    expect(body, contains('usokState: kapreSkillForGabaTurn'));
    expect(body, contains('normalAttack.blockedDamage'));
    expect(body, contains('normalAttack.suppressedByUsok'));
    expect(body, isNot(contains('SuroyGabaBeingKind.manananggal')));
  });
}
