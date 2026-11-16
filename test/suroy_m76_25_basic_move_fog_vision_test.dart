import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_court_3x10_foundation.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_fog_of_war.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';

SuroyPlayerBeing _being(SuroyPlayerBeingKind kind, int hex) => SuroyPlayerBeing(
      runtimeId: 'vision_${kind.name}',
      kind: kind,
      hex: hex,
      maxHp: 100,
      hp: 100,
      attackDamage: 10,
      attackRange: 1,
    );

void main() {
  test('M76.25 basic MOVE stat is the only controlled-Being sight radius', () {
    final sirena = _being(SuroyPlayerBeingKind.sirena, 14);
    final aswang = _being(SuroyPlayerBeingKind.aswang, 14);
    final manananggal = _being(SuroyPlayerBeingKind.manananggal, 14);

    expect(SuroyDulaGameplayParity.moveAllowance(sirena), 1);
    expect(SuroyDulaGameplayParity.moveAllowance(aswang), 2);
    expect(SuroyDulaGameplayParity.moveAllowance(manananggal), 3);

    final adjacency = <int, Set<int>>{
      for (var hex = 0; hex < SuroyCourt3x10Foundation.hexCount; hex++)
        hex: SuroyCourt3x10Foundation.adjacentHexes(hex),
    };
    final service = const SuroyHexVisibilityService();
    final sight1 = service.visibleWithin(
      originHex: 14,
      radius: SuroyDulaGameplayParity.moveAllowance(sirena),
      adjacency: adjacency,
    );
    final sight2 = service.visibleWithin(
      originHex: 14,
      radius: SuroyDulaGameplayParity.moveAllowance(aswang),
      adjacency: adjacency,
    );
    final sight3 = service.visibleWithin(
      originHex: 14,
      radius: SuroyDulaGameplayParity.moveAllowance(manananggal),
      adjacency: adjacency,
    );

    expect(sight2.containsAll(sight1), isTrue);
    expect(sight3.containsAll(sight2), isTrue);
    expect(sight2.length, greaterThan(sight1.length));
    expect(sight3.length, greaterThan(sight2.length));
  });

  test('M76.25 screen wires current controlled sight and discovery to basic MOVE', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync() + File('lib/features/suroy/domain/suroy_endgame_party_sight.dart').readAsStringSync();

    expect(source, contains('Set<int> _visibleFrom(int currentHex, {int radius = 1})'));
    expect(
      source,
      contains('radius: SuroyDulaGameplayParity.moveAllowance(being)'),
    );
    expect(
      source,
      contains('if (being.kind != SuroyPlayerBeingKind.kapre)'),
    );
    expect(
      source,
      contains('await _commitEndgameBeingDiscovery(selectedId, targetHex);'),
    );
    expect(source, isNot(contains('radius: _bakhoMobilityHexes')));
    expect(source, isNot(contains('radius: _activeSirenaWaterHexes')));
  });
}
