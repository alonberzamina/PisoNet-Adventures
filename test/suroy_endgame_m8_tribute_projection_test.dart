import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_court_bridge.dart';

void main() {
  test('M8 exposes Tribute availability and transition without defeat semantics', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    const bridge = SuroyEndgameCourtBridge();

    var projection = bridge.project(
      state: orchestrator.state,
      tributeEligibility: orchestrator.tributeEligibility,
    );
    expect(projection.tributeActionAvailable, isTrue);

    expect(orchestrator.prepareTribute().succeeded, isTrue);
    expect(orchestrator.startTributeTransition().succeeded, isTrue);
    projection = bridge.project(
      state: orchestrator.state,
      tributeEligibility: orchestrator.tributeEligibility,
    );
    expect(projection.tributeActionAvailable, isFalse);
    expect(projection.tributeTransitionActive, isTrue);
    expect(
      projection.manifestations.every(
        (manifestation) => manifestation.state.name == 'becomingTribute',
      ),
      isTrue,
    );
  });
}
