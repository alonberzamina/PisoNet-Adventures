import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M64 retry preserves selected scenario instead of forcing Lost Key', () {
    const runtime = SuroyReplayRuntime();
    final run = runtime.beginById(
      scenarioId: SuroyReplayScenarioCatalog.defenseId,
      seed: 12,
    );
    final retry = runtime.retry(run);
    expect(retry.scenario.id, SuroyReplayScenarioCatalog.defenseId);
    expect(retry.seed, 12);
  });
}
