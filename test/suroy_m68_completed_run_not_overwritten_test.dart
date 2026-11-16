import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_outcome.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M68 party-overwhelmed resolver never overwrites finished run', () {
    const runtime = SuroyReplayOutcomeRuntime();
    final active = const SuroyReplayRuntime().beginLostKey(seed: 2);
    final alreadyFailed = runtime.failIfPartyOverwhelmed(
      session: active,
      hasActiveAlliedBeing: false,
    );
    final same = runtime.failIfPartyOverwhelmed(
      session: alreadyFailed,
      hasActiveAlliedBeing: false,
    );
    expect(same.failed, isTrue);
    expect(same.objectiveState.round, alreadyFailed.objectiveState.round);
  });
}
