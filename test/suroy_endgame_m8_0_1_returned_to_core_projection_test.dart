import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/legendary_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_court_bridge.dart';

void main() {
  test('M8.0.1 excludes returned-to-Core tribute records from Court projection', () {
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

    final domainReturnedToCore = orchestrator.state.encounter.manifestations
        .where((m) => m.state == SuroyManifestationState.returnedToCore)
        .toList();
    expect(domainReturnedToCore.length, 3);

    final projection = bridge.project(
      state: orchestrator.state,
      tributeEligibility: orchestrator.tributeEligibility,
    );
    expect(projection.unplacedManifestations.length, 1);
    expect(projection.unplacedManifestations.single.beingId, 'kaptan');
    expect(
      projection.manifestations.any(
        (m) => m.state == SuroyManifestationState.returnedToCore,
      ),
      isFalse,
    );
  });
}
