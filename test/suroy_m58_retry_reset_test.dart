import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M58 retry resets run while preserving seed determinism', () {
    const runtime = SuroyReplayRuntime();
    var run = runtime.beginLostKey(seed: 88);
    final originalHex = run.objectiveState.itemHexes['lost_key'];

    run = runtime.searchAtHex(
      session: run,
      hex: originalHex!,
      carrierBeingId: 'carrier',
    ).session;

    final retry = runtime.retry(run);
    expect(retry.hasKey, isFalse);
    expect(retry.carrierBeingId, isNull);
    expect(retry.objectiveState.itemHexes['lost_key'], originalHex);
    expect(retry.pressureState.emittedWaveIds, const <String>{'lost_key.start'});
  });
}
