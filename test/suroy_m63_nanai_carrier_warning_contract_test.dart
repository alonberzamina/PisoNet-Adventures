import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M63 Nanai contains explicit Tiyanak carrier warning', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_nanai_feedback.dart',
    ).readAsStringSync();

    expect(source, contains('THE CARRIER IS MARKED'));
    expect(source, contains('noticed who carries the key'));
    expect(source, contains('carrierHarrierTiyanak'));
  });
}
