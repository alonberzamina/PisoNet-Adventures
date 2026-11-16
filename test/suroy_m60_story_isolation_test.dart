import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M60 dedicated Replay Court contains no campaign Story commit path', () {
    final runtime = File(
      'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
    ).readAsStringSync();
    final screen = File(
      'lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart',
    ).readAsStringSync();

    for (final source in <String>[runtime, screen]) {
      expect(source.contains('SuroyCampaignState'), isFalse);
      expect(source.contains('saveCampaign'), isFalse);
      expect(source.contains('storyFlags'), isFalse);
      expect(source.contains('consumedCoinIds'), isFalse);
    }
  });
}
