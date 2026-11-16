import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M57 modifier runtime remains Suroy-owned and Story-safe', () {
    final source = File(
      'lib/features/suroy/pve/domain/suroy_gaba_modifier_runtime.dart',
    ).readAsStringSync();

    expect(source.contains('DulaMatchController'), isFalse);
    expect(source.contains('LocalDula'), isFalse);
    expect(source.contains('dula_ai'), isFalse);
    expect(source.contains('consumedCoinIds'), isFalse);
    expect(source.contains('TributeTransaction'), isFalse);
  });
}
