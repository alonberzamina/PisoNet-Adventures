import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';
import 'package:pisonet_adventures/features/suroy/replay/presentation/suroy_replay_objective_presentation.dart';

void main() {
  test('M66 Hold Ground progresses by turns rather than a fake action button', () {
    final session = const SuroyReplayRuntime().beginById(
      scenarioId: SuroyReplayScenarioCatalog.holdGroundId,
      seed: 2,
    );
    expect(SuroyReplayObjectivePresentation.courtAction(session), isNull);
    expect(SuroyReplayObjectivePresentation.courtActionLabel(session), isNull);
  });
}
