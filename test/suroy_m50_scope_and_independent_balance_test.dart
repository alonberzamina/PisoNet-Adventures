import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M50 is Suroy-owned and Pagaspas remains deferred', () {
    final contract = File(
      'lib/features/suroy/pve/domain/suroy_manananggal_skill_contract.dart',
    ).readAsStringSync();
    final runtime = File(
      'lib/features/suroy/pve/domain/suroy_manananggal_skill_runtime.dart',
    ).readAsStringSync();

    expect(contract, contains('Initial Suroy PvE tuning'));
    expect(runtime.contains('DulaMatchController'), isFalse);
    expect(runtime.contains('LocalDula'), isFalse);
    expect(runtime.contains('dula_ai'), isFalse);
    // Pagaspas was intentionally deferred in M50 but implemented by M51.
    expect(runtime.contains('usePagaspas'), isTrue);
    expect(runtime.contains('Player Heart'), isFalse);
  });
}
