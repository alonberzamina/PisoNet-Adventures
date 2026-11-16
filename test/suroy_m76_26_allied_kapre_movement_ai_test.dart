import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_court_3x10_foundation.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';

void main() {
  test('M76.26 allied Kapre movement uses only established basic MOVE 1 legality', () {
    const kapre = SuroyPlayerBeing(
      runtimeId: 'ally_kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 14,
      maxHp: 150,
      hp: 150,
      attackDamage: 32,
      attackRange: 1,
    );
    final adjacency = <int, Set<int>>{
      for (var hex = 0; hex < SuroyCourt3x10Foundation.hexCount; hex++)
        hex: SuroyCourt3x10Foundation.adjacentHexes(hex),
    };

    expect(SuroyDulaGameplayParity.moveAllowance(kapre), 1);

    final legal = SuroyDulaGameplayParity.legalMovementHexes(
      being: kapre,
      adjacency: adjacency,
      occupiedHexes: const <int>{},
      enemyHexes: const <int>{},
    );

    expect(legal, isNotEmpty);
    for (final hex in legal) {
      expect(adjacency[kapre.hex], contains(hex));
    }
  });

  test('M76.26 movement is Kapre-only, deterministic and does not spend player MOVE', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    final start = source.indexOf('// M76.26: allied-AI Kapre may reposition once');
    final end = source.indexOf('        var usedUsok = false;', start);
    expect(start, greaterThanOrEqualTo(0));
    expect(end, greaterThan(start));
    final block = source.substring(start, end);

    expect(block, contains('SuroyDulaGameplayParity.legalMovementHexes('));
    expect(block, contains('being: kapre'));
    expect(block, contains('_activeProfile.canEnter(hex, _activeStoryFlags)'));
    expect(block, isNot(contains('additionalLegalHexes:')));
    expect(block, isNot(contains('_consumePlayerMoveAction(')));
    expect(block, contains('final candidateHexes = <int>['));
    expect(block, contains('kapre.hex,'));
    expect(block, contains('bestUnsuppressedRangedThreats'));
    expect(block, contains('bestHealingCoverage'));
    expect(block, contains('bestUsokCoverage'));
    expect(block, contains('bestHampasTargets'));
    expect(block, contains('if (bestMoveHex != kapre.hex)'));
    expect(block, contains('alliedAiKapreMoved = true;'));

    expect(source, contains('for (final being in partyForGabaTurn.activeBeings)'));
    expect(source, contains('var nextParty = partyForGabaTurn;'));
    expect(
      source,
      contains('if (alliedAiKapreMoved ||\n        actualPlayerDamage > 0 ||'),
    );
  });
}
