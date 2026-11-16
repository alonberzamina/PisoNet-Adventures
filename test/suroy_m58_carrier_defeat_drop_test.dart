import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M58 carrier defeat drops Lost Key without failing canonical Story', () {
    const runtime = SuroyReplayRuntime();
    var run = runtime.beginLostKey(seed: 11);
    final keyHex = run.objectiveState.itemHexes['lost_key']!;
    run = runtime.searchAtHex(
      session: run,
      hex: keyHex,
      carrierBeingId: 'carrier',
    ).session;

    final dropped = runtime.defeatCarrier(
      session: run,
      beingId: 'carrier',
    ).session;

    expect(dropped.hasKey, isFalse);
    expect(dropped.carrierBeingId, isNull);
    expect(dropped.failed, isFalse);
  });
}
