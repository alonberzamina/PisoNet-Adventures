import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M64 expansion remains replay-only and does not expose map selection', () {
    final scenario = File(
      'lib/features/suroy/replay/domain/suroy_replay_scenario.dart',
    ).readAsStringSync();
    final runtime = File(
      'lib/features/suroy/replay/domain/suroy_replay_runtime.dart',
    ).readAsStringSync();

    for (final source in <String>[scenario, runtime]) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('saveCampaign'), isFalse);
      expect(source.contains('consumedCoinIds'), isFalse);
    }
    expect(scenario.contains('choose map'), isFalse);
  });
}
