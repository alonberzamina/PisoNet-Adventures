import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M55 cross-Being runtime stays Suroy-owned and Story-safe', () {
    final source = File(
      'lib/features/suroy/pve/domain/suroy_cross_being_interaction_runtime.dart',
    ).readAsStringSync();

    expect(source.contains('DulaMatchController'), isFalse);
    expect(source.contains('LocalDula'), isFalse);
    expect(source.contains('dula_ai'), isFalse);
    expect(source.contains('Player Heart'), isFalse);
    expect(source.contains('consumedCoinIds'), isFalse);
    expect(source.toLowerCase().contains('tribute'), isFalse);
  });
}
