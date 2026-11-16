import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M40 Basic Attack sends the selected GABA id to combat runtime', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    final start = source.indexOf('Future<void> _attackNearestGaba()');
    final end = source.indexOf('void _runGabaTurn()', start);
    final region = source.substring(start, end);

    expect(region, contains('final targetId = _selectedActiveGabaEnemyId;'));
    expect(region, contains('targetId: targetId'));
    expect(region, isNot(contains('enemies.sort(')));
    expect(region, contains('_consumePlayerAttackAction(attacker.runtimeId)'));
  });
}
