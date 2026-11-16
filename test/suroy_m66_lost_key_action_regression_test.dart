import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/presentation/suroy_replay_objective_presentation.dart';

void main() {
  test('M66 Lost Key still starts with SEARCH action', () {
    final session = const SuroyReplayRuntime().beginLostKey(seed: 1);
    expect(
      SuroyReplayObjectivePresentation.courtAction(session),
      SuroyReplayCourtAction.search,
    );
    expect(
      SuroyReplayObjectivePresentation.courtActionLabel(session),
      'SEARCH',
    );
  });
}
