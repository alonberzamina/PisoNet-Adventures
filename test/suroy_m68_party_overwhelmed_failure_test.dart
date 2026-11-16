import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_outcome.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M68 active Replay fails when no allied Being remains', () {
    final session = const SuroyReplayRuntime().beginLostKey(seed: 1);
    final failed = const SuroyReplayOutcomeRuntime().failIfPartyOverwhelmed(
      session: session,
      hasActiveAlliedBeing: false,
    );
    expect(failed.failed, isTrue);
  });
}
