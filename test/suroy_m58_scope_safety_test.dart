import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M58 replay runtime remains isolated from Dula and permanent sacrifice', () {
    final runtime = File(
      'lib/features/suroy/replay/domain/suroy_replay_runtime.dart',
    ).readAsStringSync();
    final session = File(
      'lib/features/suroy/replay/domain/suroy_replay_session.dart',
    ).readAsStringSync();

    for (final source in <String>[runtime, session]) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('dula_ai'), isFalse);
      expect(source.contains('TributeTransaction'), isFalse);
    }
  });
}
