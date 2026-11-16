import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M40 Tae Throw uses selected target and keeps failed attempts free', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    final start = source.indexOf('Future<void> _useTaeThrow()');
    final end = source.indexOf('Future<void> _useBakho()', start);
    final region = source.substring(start, end);

    expect(region, contains('final targetId = _selectedActiveGabaEnemyId;'));
    expect(region, contains('targetId: targetId'));
    expect(region, isNot(contains('enemies.sort(')));

    final targetGuard = region.indexOf('if (targetId == null)');
    final consume = region.indexOf('_consumePlayerAttackAction');
    expect(targetGuard, greaterThanOrEqualTo(0));
    expect(consume, greaterThan(targetGuard));
  });
}
