import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';
import 'package:pisonet_adventures/features/suroy/replay/presentation/suroy_replay_objective_presentation.dart';

void main() {
  test('M66 Escape gets explicit ESCAPE interaction', () {
    final session = const SuroyReplayRuntime().beginById(
      scenarioId: SuroyReplayScenarioCatalog.escapeId,
      seed: 3,
    );
    expect(
      SuroyReplayObjectivePresentation.courtAction(session),
      SuroyReplayCourtAction.escape,
    );
    expect(SuroyReplayObjectivePresentation.courtActionLabel(session), 'ESCAPE');
  });
}
