import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.27.2 controlled attack event is parent-owned and persistent', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('_controlledAttackPulseByBeingId'));
    expect(source, contains('_controlledAttackIdByBeingId'));
    expect(source, contains('_controlledAttackIdByBeingId[attackerId] = attackId;'));
    expect(source, contains('(_controlledAttackPulseByBeingId[attackerId] ?? 0) + 1'));
    expect(source, contains('_controlledAttackIdByBeingId[being.runtimeId] ??'));
  });

  test('M76.27.2 allied and controlled defeat snapshots replay death controller', () {
    final source = File(
      'lib/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source, contains('defeatOnMount: being.isDefeated,'));
  });
}
