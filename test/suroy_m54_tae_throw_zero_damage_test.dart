import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M54 Tae Throw remains status-only zero-damage control', () {
    final contract = File(
      'lib/features/suroy/pve/domain/suroy_tiyanak_skill_contract.dart',
    ).readAsStringSync();
    final runtime = File(
      'lib/features/suroy/pve/domain/suroy_special_skill.dart',
    ).readAsStringSync();

    expect(contract, contains('static const int taeThrowDamage = 0;'));
    expect(runtime, contains('disableAttackForTurns('));
    expect(runtime.contains('playerAttack('), isTrue);
    expect(
      runtime.substring(
        runtime.indexOf('SuroySpecialSkillResult useTaeThrow'),
        runtime.indexOf('Set<int> bakhoZone'),
      ).contains('playerAttack('),
      isFalse,
    );
  });
}
