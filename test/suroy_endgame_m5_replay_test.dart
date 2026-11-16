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
  test('M5 postBattle state replays to authoritative pre-Tribute checkpoint', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    reachClimax(orchestrator);
    orchestrator.beginClimaxEncounter();
    orchestrator.resolveClimaxEncounter(SuroyClimaxResultKind.victory);
    expect(orchestrator.state.encounter.phase, SuroyEncounterPhase.postBattle);

    orchestrator.replay();
    expect(orchestrator.state.encounter.phase, SuroyEncounterPhase.tributeAvailable);
    expect(orchestrator.state.encounter.result, isNull);
    expect(orchestrator.state.climaxSession, isNull);
    expect(orchestrator.state.encounter.manifestations.length, 3);
    expect(orchestrator.state.encounter.manifestations.any((m) => m.beingId == 'kaptan'), isFalse);
  });
}
