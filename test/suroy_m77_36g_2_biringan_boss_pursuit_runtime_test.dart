import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_biringan_boss_pursuit_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_combatant.dart';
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
  const runtime = SuroyBook1BiringanBossPursuitRuntime();
  const boss = SuroyBook1BossCombatant(
    runtimeId: 'book1_boss_manananggal',
    boss: SuroyBook1EndgameBoss.manananggal,
    hex: 28,
    maxHp: 70,
    hp: 70,
  );

  Set<int> allHexes() =>
      <int>{for (var hex = 0; hex < SuroyHexRules.hexCount; hex++) hex};

  test('M77.36G.2 preserves Dula upper-body Move 3 contract', () {
    expect(
      SuroyBook1BiringanBossPursuitRuntime.manananggalUpperMoveAllowance,
      3,
    );
  });

  test('M77.36G.2 pursues nearest active allied physical body', () {
    final target = List<int>.generate(SuroyHexRules.hexCount, (i) => i)
        .where((hex) => SuroyHexRules.distance(boss.hex, hex) >= 4)
        .toList()
      ..sort((a, b) {
        final byDistance = SuroyHexRules.distance(boss.hex, a)
            .compareTo(SuroyHexRules.distance(boss.hex, b));
        if (byDistance != 0) return byDistance;
        return a.compareTo(b);
      });
    expect(target.length, greaterThan(1));

    final nearestHex = target.first;
    final farthestHex = target.last;
    expect(
      SuroyHexRules.distance(boss.hex, nearestHex),
      lessThan(SuroyHexRules.distance(boss.hex, farthestHex)),
    );

    final party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        'near': ally('near', SuroyPlayerBeingKind.aswang, nearestHex),
        'far': ally(
          'far',
          SuroyPlayerBeingKind.duwende,
          farthestHex,
        ),
      },
    );

    final result = runtime.resolve(
      boss: boss,
      partyState: party,
      accessibleHexes: allHexes(),
      occupiedHexes: <int>{
        for (final being in party.activeBeings) ...being.occupiedHexes,
      },
    );

    expect(result.moved, isTrue);
    expect(result.targetBeingId, 'near');
    expect(
      SuroyHexRules.distance(result.toHex, result.targetHex!),
      lessThan(SuroyHexRules.distance(result.fromHex, result.targetHex!)),
    );
    expect(
      SuroyHexRules.distance(result.fromHex, result.toHex),
      lessThanOrEqualTo(3),
    );
  });

  test('M77.36G.2 occupied hexes block traversal and destination', () {
    final adjacent = SuroyHexRules.adjacentHexes(boss.hex).toList()..sort();
    final occupied = adjacent.toSet();
    final party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        'target': ally('target', SuroyPlayerBeingKind.aswang, 0),
      },
    );

    final result = runtime.resolve(
      boss: boss,
      partyState: party,
      accessibleHexes: allHexes(),
      occupiedHexes: occupied,
    );

    expect(result.moved, isFalse);
    expect(result.toHex, boss.hex);
  });

  test('M77.36G.2 split body is considered physically without duplicate identity', () {
    final candidates = List<int>.generate(SuroyHexRules.hexCount, (i) => i)
        .where((hex) => SuroyHexRules.distance(boss.hex, hex) >= 4)
        .toList()
      ..sort();
    expect(candidates.length, greaterThan(1));

    final lowerNearBoss = SuroyHexRules.adjacentHexes(boss.hex).toList()..sort();
    expect(lowerNearBoss, isNotEmpty);

    final party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        'split': ally(
          'split',
          SuroyPlayerBeingKind.manananggal,
          candidates.first,
          secondaryHex: lowerNearBoss.first,
        ),
      },
    );

    final result = runtime.resolve(
      boss: boss,
      partyState: party,
      accessibleHexes: allHexes(),
      occupiedHexes: party.activeBeings
          .expand((being) => being.occupiedHexes)
          .toSet(),
    );

    expect(result.targetBeingId, 'split');
    expect(result.targetHex, lowerNearBoss.first);
  });

  test('M77.36G.2 pursuit remains outside generic GABA engine', () {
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
