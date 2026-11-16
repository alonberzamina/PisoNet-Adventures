import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M46 exposes Nakaugat status without modifying M45 active-skill files', () {
    final map = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final passive = File(
      'lib/features/suroy/pve/domain/suroy_kapre_nakaugat.dart',
    ).readAsStringSync();

    expect(map, contains("Key('m46_nakaugat_status')"));
    expect(map, contains("'NAKAUGAT +"));

    expect(passive.contains('DulaMatchController'), isFalse);
    expect(passive.contains('LocalDula'), isFalse);
    expect(passive.contains('dula_ai'), isFalse);
    expect(passive.contains('consumedCoinIds'), isFalse);
    expect(passive.toLowerCase().contains('tribute'), isFalse);
  });
}
