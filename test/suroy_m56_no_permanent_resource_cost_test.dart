import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M56 replay foundation does not consume Coins or sacrifice Beings', () {
    final scenario = File(
      'lib/features/suroy/replay/domain/suroy_replay_scenario.dart',
    ).readAsStringSync();
    final runtime = File(
      'lib/features/suroy/replay/domain/suroy_replay_runtime.dart',
    ).readAsStringSync();

    for (final source in <String>[scenario, runtime]) {
      expect(source.contains('consumedCoinIds'), isFalse);
      expect(source.contains('permanentSacrifice'), isFalse);
      expect(source.contains('TributeTransaction'), isFalse);
    }
  });
}
