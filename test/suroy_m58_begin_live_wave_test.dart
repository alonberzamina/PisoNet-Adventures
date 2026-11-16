import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M58 Lost Key begins with live GABA start wave', () {
    final run = const SuroyReplayRuntime().beginLostKey(seed: 9);

    expect(run.pressureState.emittedWaveIds, contains('lost_key.start'));
    expect(run.pveState.activeEnemies.length, 2);
  });
}
