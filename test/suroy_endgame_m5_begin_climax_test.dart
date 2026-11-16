import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/legendary_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_climax_encounter.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';

void reachClimax(SuroyEndgamePrototypeOrchestrator orchestrator) {
  orchestrator.prepareTribute();
  orchestrator.startTributeTransition();
  orchestrator.commitTribute();
  orchestrator.beginLegendaryManifestation();
  while (orchestrator.state.legendarySession!.stage !=
      LegendaryManifestationStage.complete) {
    orchestrator.advanceLegendaryManifestation();
  }
}

void main() {
  test('M5 starts climax only after KAPTAN is actively manifested', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    reachClimax(orchestrator);

    final outcome = orchestrator.beginClimaxEncounter();
    expect(outcome.succeeded, isTrue);
    expect(orchestrator.state.encounter.phase, SuroyEncounterPhase.climax);
    expect(orchestrator.state.climaxSession!.stage, SuroyClimaxStage.engaged);
    expect(orchestrator.state.climaxSession!.heroCombatAvailable, isTrue);
  });

  test('M5 cannot begin climax before legendary manifestation completes', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    final outcome = orchestrator.beginClimaxEncounter();
    expect(outcome.succeeded, isFalse);
    expect(outcome.failure!.code, 'wrong_encounter_phase');
  });
}
