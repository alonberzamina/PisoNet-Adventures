import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M61 Replay skills do not introduce Story campaign mutation', () {
    final files = <String>[
      File(
        'lib/features/suroy/replay/domain/suroy_replay_skill_runtime.dart',
      ).readAsStringSync(),
      File(
        'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
      ).readAsStringSync(),
    ];

    for (final source in files) {
      expect(source.contains('SuroyCampaignState'), isFalse);
      expect(source.contains('saveCampaign'), isFalse);
      expect(source.contains('consumedCoinIds'), isFalse);
      expect(source.contains('TributeTransaction'), isFalse);
    }
  });
}
