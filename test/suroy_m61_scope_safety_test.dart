import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M61 remains isolated from Dula Local Dula and Dula AI', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
    ).readAsStringSync();

    expect(source.contains('DulaMatchController'), isFalse);
    expect(source.contains('LocalDula'), isFalse);
    expect(source.contains('dula_ai'), isFalse);
  });
}
