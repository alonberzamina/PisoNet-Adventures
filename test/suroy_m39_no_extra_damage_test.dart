import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M39 Tae Throw implementation contains no damage application', () {
    final source = File(
      'lib/features/suroy/pve/domain/suroy_special_skill.dart',
    ).readAsStringSync();

    final start = source.indexOf('SuroySpecialSkillResult useTaeThrow');
    final end = source.indexOf('Set<int> bakhoZone', start);
    final region = source.substring(start, end);

    expect(region.contains('damage:'), isFalse);
    expect(region.contains('playerAttack('), isFalse);
    expect(region.contains('defeatEnemy'), isFalse);
    expect(region, contains('disableAttackForTurns('));
    expect(
      region,
      contains('SuroyTiyanakSkillContract.taeThrowAttackDisabledTurns'),
    );
  });
}
