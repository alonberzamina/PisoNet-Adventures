import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/legendary_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';

void reachClimax(SuroyEndgamePrototypeOrchestrator orchestrator) {
  orchestrator.prepareTribute();
  orchestrator.startTributeTransition();
  orchestrator.commitTribute();
  orchestrator.beginLegendaryManifestation();
  while (orchestrator.state.legendarySession!.stage != LegendaryManifestationStage.complete) {
    orchestrator.advanceLegendaryManifestation();
  }
}

void main() {
  test('M5 preserves M4 legacy resolveClimax shortcut', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    reachClimax(orchestrator);
    final outcome = orchestrator.resolveClimax('leviathan_defeated');
    expect(outcome.succeeded, isTrue);
    expect(orchestrator.state.encounter.phase, SuroyEncounterPhase.resolved);
    expect(orchestrator.state.encounter.completed, isTrue);
    expect(orchestrator.state.campaign.endgameResult, 'leviathan_defeated');
  });
}
