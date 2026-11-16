import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M60 Replay Court remains isolated from Dula and permanent sacrifice', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
    ).readAsStringSync();

    expect(source.contains('DulaMatchController'), isFalse);
    expect(source.contains('LocalDula'), isFalse);
    expect(source.contains('dula_ai'), isFalse);
    expect(source.contains('TributeTransaction'), isFalse);
  });
}
