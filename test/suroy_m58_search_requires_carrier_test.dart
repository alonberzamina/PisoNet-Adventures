import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M58 key cannot be collected without an allied carrier identity', () {
    final runtime = const SuroyReplayRuntime();
    final run = runtime.beginLostKey(seed: 77);
    final keyHex = run.objectiveState.itemHexes['lost_key']!;

    final result = runtime.searchAtHex(
      session: run,
      hex: keyHex,
      carrierBeingId: null,
    );

    expect(result.session.hasKey, isFalse);
    expect(result.session.carrierBeingId, isNull);
  });
}
