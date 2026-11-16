import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M43 Amoy Dugo is damage-only and remains isolated to Suroy', () {
    final runtime = File(
      'lib/features/suroy/pve/domain/suroy_player_being_combat_runtime.dart',
    ).readAsStringSync();
    final affinity = File(
      'lib/features/suroy/pve/domain/suroy_book1_hex_affinity_registry.dart',
    ).readAsStringSync();

    expect(runtime, contains('amoyDugoBonus'));
    expect(runtime, isNot(contains('heal(')));
    expect(runtime, isNot(contains('Player damage')));
    expect(affinity.contains('DulaMatchController'), isFalse);
    expect(affinity.contains('prototype_combat_profiles'), isFalse);
    expect(affinity.contains('LocalDula'), isFalse);
  });
}
