import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M63 Nanai covers all six GABA tactical personalities', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_nanai_feedback.dart',
    ).readAsStringSync();

    expect(source, contains('isolatedHunterAswang'));
    expect(source, contains('carrierHarrierTiyanak'));
    expect(source, contains('chargingTikbalang'));
    expect(source, contains('zoneAnchorKapre'));
    expect(source, contains('waterStalkerSirena'));
    expect(source, contains('territorialDuwende'));
  });
}
