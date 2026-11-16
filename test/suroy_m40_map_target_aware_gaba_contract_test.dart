import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M40 Story Court gives GABA AI real allied Being targets and applies per-target damage', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    final start = source.indexOf('void _runGabaTurn()');
    expect(start, greaterThanOrEqualTo(0));
    final pressureMethod = RegExp(
      r'\bbool\s+_applyObjectivePressure\s*\(',
    ).firstMatch(source.substring(start));
    expect(pressureMethod, isNotNull);
    final end = start + pressureMethod!.start;
    expect(end, greaterThan(start));
    final region = source.substring(start, end);

    expect(region, contains('resolveAgainstTargets('));
    expect(region, contains('SuroyPveEnemyTarget('));
    expect(region, contains("runtimeId: '\${being.runtimeId}::upper'"));
    expect(region, contains('damageRecipientId: being.runtimeId'));
    expect(region, contains('hex: being.hex'));
    expect(region, contains('hp: being.hp'));
    // M52 processes ordered enemy actions so Tabi-Tabi Po can absorb
    // the first real damaging hit before party HP is updated.
    expect(region, contains('for (final action in result.actions)'));
    expect(region, contains('final targetId = action.targetBeingId'));
    expect(region, contains('runtimeId: targetId'));
    expect(region, isNot(contains('playerHex: _currentStoryHex')));
  });
}
