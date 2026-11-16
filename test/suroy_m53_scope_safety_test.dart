import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M53 remains Suroy-owned and preserves Story safety', () {
    final runtime = File(
      'lib/features/suroy/pve/domain/suroy_sirena_skill_runtime.dart',
    ).readAsStringSync();

    expect(runtime.contains('DulaMatchController'), isFalse);
    expect(runtime.contains('LocalDula'), isFalse);
    expect(runtime.contains('dula_ai'), isFalse);
    expect(runtime.contains('Player Heart'), isFalse);
    expect(runtime.contains('consumedCoinIds'), isFalse);
    expect(runtime.toLowerCase().contains('tribute'), isFalse);
  });
}
