import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';
import 'package:pisonet_adventures/features/suroy/replay/presentation/suroy_replay_objective_presentation.dart';

void main() {
  test('M66 Ritual Disruption gets explicit DISRUPT interaction', () {
    final session = const SuroyReplayRuntime().beginById(
      scenarioId: SuroyReplayScenarioCatalog.ritualDisruptionId,
      seed: 4,
    );
    expect(
      SuroyReplayObjectivePresentation.courtAction(session),
      SuroyReplayCourtAction.disrupt,
    );
    expect(SuroyReplayObjectivePresentation.courtActionLabel(session), 'DISRUPT');
  });
}
