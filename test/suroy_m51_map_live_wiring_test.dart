import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M51 Story Court wires Pagaspas, cooldown state, Usok dispersion and ATTACK use', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyManananggalSkillState _manananggalSkillState'));
    expect(source, contains('_activeManananggalSkillRuntime.usePagaspas'));
    expect(
      source,
      contains('SuroyCrossBeingInteractionRuntime().resolvePagaspasTerrain'),
    );
    expect(source, contains('terrain.usokDispersed'));
    expect(source, contains('_consumePlayerAttackAction(attacker.runtimeId)'));
    expect(source, contains("Key('m51_pagaspas')"));
  });
}
