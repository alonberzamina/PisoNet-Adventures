import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M61 Sirena Replay movement includes Water Travel validation', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
    ).readAsStringSync();

    expect(source, contains('validateWaterTravel('));
    expect(source, contains("movementName = 'WATER TRAVEL'"));
  });
}
