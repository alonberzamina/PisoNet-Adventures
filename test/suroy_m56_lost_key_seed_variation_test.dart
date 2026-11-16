import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M56 Lost Key placement remains inside approved candidate set', () {
    const candidates = <int>{5, 13, 21, 23};

    for (var seed = 1; seed <= 12; seed++) {
      final run = const SuroyReplayRuntime().beginLostKey(seed: seed);
      expect(candidates, contains(run.objectiveState.itemHexes['lost_key']));
    }
  });
}
