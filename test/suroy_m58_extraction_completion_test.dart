import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M58 correct carrier extraction completes replay and emits final wave', () {
    const runtime = SuroyReplayRuntime();
    var run = runtime.beginLostKey(seed: 5);
    final keyHex = run.objectiveState.itemHexes['lost_key']!;
    run = runtime.searchAtHex(
      session: run,
      hex: keyHex,
      carrierBeingId: 'carrier',
    ).session;

    final result = runtime.reachExtraction(
      session: run,
      hex: 27,
      carrierBeingId: 'carrier',
    );

    expect(result.session.completed, isTrue);
    expect(
      result.session.pressureState.emittedWaveIds,
      contains('lost_key.extraction_pressure'),
    );
    expect(result.spawnedEnemyIds.length, 2);
  });
}
