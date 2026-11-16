import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M56 Lost Key replay cannot commit canonical Story state', () {
    final run = const SuroyReplayRuntime().beginLostKey(seed: 44);

    expect(run.scenario.objective.storyFlagOnComplete, isNull);
    expect(run.scenario.canonicalStoryMutationAllowed, isFalse);
    expect(const SuroyReplayRuntime().mayCommitCanonicalStory(run), isFalse);
  });
}
