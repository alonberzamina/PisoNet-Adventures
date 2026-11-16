import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M56 replay foundation remains Suroy-owned and isolated from Dula', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_scenario.dart',
    ).readAsStringSync();

    expect(source.contains('DulaMatchController'), isFalse);
    expect(source.contains('LocalDula'), isFalse);
    expect(source.contains('dula_ai'), isFalse);
    expect(source.contains('Player Heart'), isFalse);
  });
}
