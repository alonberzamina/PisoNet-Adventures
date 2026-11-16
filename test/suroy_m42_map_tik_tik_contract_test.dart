import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M42 Story Court wires Tik-tik to selected target and ATTACK economy', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    final start = source.indexOf('Future<void> _useTikTik()');
    final end = source.indexOf('Future<void> _useBalatKayo()', start);
    final region = source.substring(start, end);

    expect(region, contains('final targetId = _selectedActiveGabaEnemyId;'));
    expect(region, contains('_activeAswangSkillRuntime.useTikTik'));
    expect(region, contains('partyState: _playerParty'));
    expect(region, contains('targetId: targetId'));
    expect(region, contains('_consumePlayerAttackAction(attacker.runtimeId)'));
    expect(region, contains('await _commitCompletedCanonicalDavaoPlayerAttack('));
  });
}
