import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/legendary_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_court_bridge.dart';

void main() {
  test('M8 exposes KAPTAN as unplaced legendary manifestation at climax handoff', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    const bridge = SuroyEndgameCourtBridge();

    orchestrator.prepareTribute();
    orchestrator.startTributeTransition();
    orchestrator.commitTribute();
    orchestrator.beginLegendaryManifestation();
    while (orchestrator.state.legendarySession!.stage !=
        LegendaryManifestationStage.complete) {
      expect(orchestrator.advanceLegendaryManifestation().succeeded, isTrue);
    }

    final projection = bridge.project(
      state: orchestrator.state,
      tributeEligibility: orchestrator.tributeEligibility,
    );
    expect(projection.climaxReady, isTrue);
    expect(projection.legendaryPresentationActive, isFalse);
    expect(projection.inputLocked, isFalse);
    expect(projection.unplacedManifestations.length, 1);
    expect(projection.unplacedManifestations.single.beingId, 'kaptan');
  });
}
