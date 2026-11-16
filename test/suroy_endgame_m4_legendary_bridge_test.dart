import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/legendary_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';

void main() {
  test('M4 bridges committed Tribute into complete KAPTAN manifestation', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    orchestrator.prepareTribute();
    orchestrator.startTributeTransition();
    orchestrator.commitTribute();

    final begin = orchestrator.beginLegendaryManifestation();
    expect(begin.succeeded, isTrue);
    expect(
      orchestrator.state.currentLegendaryCue,
      LegendaryPresentationCue.lockEncounterInput,
    );

    while (orchestrator.state.legendarySession!.stage !=
        LegendaryManifestationStage.complete) {
      expect(orchestrator.advanceLegendaryManifestation().succeeded, isTrue);
    }

    expect(orchestrator.state.encounter.phase, SuroyEncounterPhase.climax);
    final kaptan = orchestrator.state.encounter.manifestations.singleWhere(
      (m) => m.beingId == 'kaptan',
    );
    expect(kaptan.state, SuroyManifestationState.manifested);
    expect(kaptan.sourceCoinId, SuroyEndgamePrototypeIds.goldCoinItemId);
    expect(
      orchestrator.state.encounter.manifestations
          .where((m) => m.beingId != 'kaptan')
          .every((m) => m.state == SuroyManifestationState.returnedToCore),
      isTrue,
    );
  });
}
