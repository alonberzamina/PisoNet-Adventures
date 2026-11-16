import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M64 generic begin starts any catalog scenario with start pressure', () {
    final run = const SuroyReplayRuntime().beginById(
      scenarioId: SuroyReplayScenarioCatalog.survivalId,
      seed: 64,
    );
    expect(run.scenario.id, SuroyReplayScenarioCatalog.survivalId);
    expect(run.pressureState.emittedWaveIds, isNotEmpty);
    expect(run.pveState.activeEnemies, isNotEmpty);
  });
}
