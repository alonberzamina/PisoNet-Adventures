import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/legendary_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_court_bridge.dart';

void main() {
  test('M8 exposes deterministic legendary presentation cue and input lock', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    const bridge = SuroyEndgameCourtBridge();

    orchestrator.prepareTribute();
    orchestrator.startTributeTransition();
    orchestrator.commitTribute();
    expect(orchestrator.beginLegendaryManifestation().succeeded, isTrue);

    final projection = bridge.project(
      state: orchestrator.state,
      tributeEligibility: orchestrator.tributeEligibility,
    );
    expect(projection.legendaryPresentationActive, isTrue);
    expect(
      projection.legendaryCue,
      LegendaryPresentationCue.lockEncounterInput,
    );
    expect(projection.inputLocked, isTrue);
    expect(projection.placedManifestations, isEmpty);
  });
}
