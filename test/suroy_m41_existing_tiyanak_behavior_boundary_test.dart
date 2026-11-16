import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M41 identity-only work does not rewrite Tae Throw or Bakho runtime rules', () {
    final source = File(
      'lib/features/suroy/pve/domain/suroy_special_skill.dart',
    ).readAsStringSync();

    expect(source, contains('disableAttackForTurns('));
    expect(
      source,
      contains('SuroyTiyanakSkillContract.taeThrowAttackDisabledTurns'),
    );
    expect(
      source,
      contains('SuroyTiyanakSkillContract.taeThrowRange'),
    );
    expect(source, contains('tiyanak.hex'));
    expect(source, contains('...?adjacency[tiyanak.hex]'));
  });
}
