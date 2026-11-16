import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/legendary_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';

void resolvePrototype(SuroyEndgamePrototypeOrchestrator orchestrator) {
  orchestrator.prepareTribute();
  orchestrator.startTributeTransition();
  orchestrator.commitTribute();
  orchestrator.beginLegendaryManifestation();
  while (orchestrator.state.legendarySession!.stage !=
      LegendaryManifestationStage.complete) {
    orchestrator.advanceLegendaryManifestation();
  }
  orchestrator.resolveClimax('leviathan_defeated');
}

void expectFreshCheckpoint(SuroyEndgamePrototypeOrchestrator orchestrator) {
  expect(orchestrator.state.encounter.phase, SuroyEncounterPhase.tributeAvailable);
  expect(orchestrator.state.encounter.completed, isFalse);
  expect(orchestrator.state.encounter.result, isNull);
  expect(orchestrator.state.campaign.endgameResult, isNull);
  expect(orchestrator.state.tribute, isNull);
  expect(orchestrator.state.legendarySession, isNull);
  expect(orchestrator.state.currentLegendaryCue, isNull);
  expect(orchestrator.state.encounter.manifestations.length, 3);
  expect(
    orchestrator.state.encounter.manifestations.every(
      (m) => m.state == SuroyManifestationState.battleActive,
    ),
    isTrue,
  );
  expect(orchestrator.state.encounter.manifestations.any((m) => m.beingId == 'kaptan'), isFalse);
  expect(orchestrator.tributeEligibility.eligible, isTrue);
}

void main() {
  test('M4 reset restores checkpoint from an in-progress Tribute', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    orchestrator.prepareTribute();
    orchestrator.startTributeTransition();

    expect(orchestrator.resetToCheckpoint().succeeded, isTrue);
    expectFreshCheckpoint(orchestrator);
  });

  test('M4 replay restores checkpoint after completed endgame', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    resolvePrototype(orchestrator);
    expect(orchestrator.state.encounter.phase, SuroyEncounterPhase.resolved);

    expect(orchestrator.replay().succeeded, isTrue);
    expectFreshCheckpoint(orchestrator);
  });
}
