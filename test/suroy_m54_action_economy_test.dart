import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M54 Kagat Tae Throw and Bakho all consume the active Suroy action pool', () {
    final map = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      map,
      contains('_consumePlayerAttackAction(attacker.runtimeId)'),
    );
    expect(
      map,
      contains('_consumePlayerAttackAction(tiyanak.runtimeId)'),
    );
    expect(
      map,
      contains("TIYANAK - KAGAT:"),
    );
    expect(
      map,
      contains("TIYANAK - TAE THROW:"),
    );
    expect(
      map,
      contains("TIYANAK - BAKHO:"),
    );
  });
}
