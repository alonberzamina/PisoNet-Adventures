import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.36E Pagaspas movement presentation uses gameplay move result only', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('_pagaspasForcedMoveSerialByVisualId'));
    expect(source, contains('_pagaspasForcedMoveFromHexByVisualId'));
    expect(
      source,
      contains('bossPagaspasResult.movedFromHexByBeingId.entries'),
    );
    expect(
      source,
      contains('bossPagaspasResult.movedToHexByBeingId[beingId]'),
    );
    expect(
      source,
      contains('final visualId = movedBeing.hex == toHex'),
    );
    expect(source, contains(r"'${beingId}:lower'"));

    expect(
      source,
      isNot(contains('bossPagaspasResult.blockedBeingIds.map')),
    );
    expect(
      source,
      isNot(contains('bossPagaspasResult.affectedHexes.map')),
    );
  });

  test('M77.36E upper and split-lower figures receive independent move routes', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('_pagaspasForcedMoveSerialByVisualId[being.runtimeId]'),
    );
    expect(
      source,
      contains(r"'${being.runtimeId}:lower'"),
    );
    expect(
      source,
      contains('_pagaspasForcedMoveFromHexByVisualId[being.runtimeId]'),
    );
  });

  test('M77.36E canonical boss Pagaspas presentation remains isolated', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final engine = File(
      'lib/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart',
    ).readAsStringSync();

    expect(source, contains("'manananggal_pagaspas'"));
    expect(
      source,
      contains('_gabaAttackPulseById[boss.runtimeId]'),
    );
    expect(engine, isNot(contains('SuroyGabaBeingKind.manananggal')));
  });
}
