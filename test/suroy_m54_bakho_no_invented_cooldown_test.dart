import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tiyanak_skill_contract.dart';

void main() {
  test('M54 does not invent a separate Bakho cooldown', () {
    expect(SuroyTiyanakSkillContract.bakhoHasSeparateCooldown, isFalse);

    final map = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    final start = map.indexOf('Future<void> _useBakho()');
    final end = map.indexOf('Future<void> _attackNearestGaba()', start);
    final region = map.substring(start, end);

    expect(region, contains('_canPlayerAttackAction(tiyanak.runtimeId)'));
    expect(region, contains('_consumePlayerAttackAction(tiyanak.runtimeId)'));
    expect(region.toLowerCase().contains('cooldown'), isFalse);
  });
}
