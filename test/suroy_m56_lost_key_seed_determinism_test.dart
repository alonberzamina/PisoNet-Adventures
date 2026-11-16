import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M56 same replay seed produces same Lost Key placement', () {
    final a = const SuroyReplayRuntime().beginLostKey(seed: 77);
    final b = const SuroyReplayRuntime().beginLostKey(seed: 77);

    expect(a.objectiveState.itemHexes, b.objectiveState.itemHexes);
    expect(a.objectiveState.itemHexes['lost_key'], isNotNull);
  });
}
