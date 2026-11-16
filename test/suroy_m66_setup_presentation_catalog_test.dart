import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';
import 'package:pisonet_adventures/features/suroy/replay/presentation/suroy_replay_objective_presentation.dart';

void main() {
  test('M66 every selectable scenario has player-facing objective copy', () {
    for (final id in SuroyReplayScenarioCatalog.expandableScenarioIds) {
      final p = SuroyReplayObjectivePresentation.forScenarioId(id);
      expect(p.setupTitle, isNotEmpty);
      expect(p.setupSubtitle, isNotEmpty);
      expect(p.setupBody, isNotEmpty);
      expect(p.courtObjectiveLabel, isNotEmpty);
    }
  });
}
