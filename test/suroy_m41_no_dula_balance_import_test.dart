import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M41 identity registry does not import Dula profiles or balance values', () {
    final source = File(
      'lib/features/suroy/pve/domain/suroy_canonical_skill_registry.dart',
    ).readAsStringSync();

    expect(source.contains('prototype_combat_profiles'), isFalse);
    expect(source.contains('DulaMatchController'), isFalse);
    expect(source.contains('AttackRange'), isFalse);
    expect(source.contains('damage:'), isFalse);
    expect(source.contains('maxHp'), isFalse);
  });
}
