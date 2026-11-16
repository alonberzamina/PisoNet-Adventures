import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M39 Story Court wires Tiyanak skills into M38 ATTACK economy', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('_useTaeThrow'));
    expect(source, contains('_useBakho'));
    expect(source, contains("Key('m39_tae_throw')"));
    expect(source, contains("Key('m39_bakho')"));
    expect(source, contains('_consumePlayerAttackAction(attacker.runtimeId)'));
    expect(source, contains('_consumePlayerAttackAction(tiyanak.runtimeId)'));
    expect(source, contains('_bakhoMobilityHexes'));
  });
}
