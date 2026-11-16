import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M58 extraction requires the actual Lost Key carrier', () {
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
      carrierBeingId: 'other',
    );

    expect(result.session.completed, isFalse);
    expect(result.message, contains('carrier'));
  });
}
