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
  while (orchestrator.state.legendarySession!.stage != LegendaryManifestationStage.complete) {
    orchestrator.advanceLegendaryManifestation();
  }
}

void main() {
  test('M5 victory moves climax to postBattle with Leviathan defeated', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    reachClimax(orchestrator);
    orchestrator.beginClimaxEncounter();

    final outcome = orchestrator.resolveClimaxEncounter(SuroyClimaxResultKind.victory);
    expect(outcome.succeeded, isTrue);
    expect(orchestrator.state.encounter.phase, SuroyEncounterPhase.postBattle);
    expect(orchestrator.state.encounter.result, 'leviathan_defeated');
    expect(orchestrator.state.encounter.completed, isFalse);
    expect(orchestrator.state.climaxSession!.result!.kind, SuroyClimaxResultKind.victory);
    expect(orchestrator.state.climaxSession!.opponentStatus, SuroyClimaxActorStatus.defeated);
  });
}
